import 'dart:async';
import 'dart:convert';

import 'package:hive_ce/hive_ce.dart';

import 'account_api.dart';
import 'journal.dart';
import 'saved_data.dart';

/// Who is signed in on this device.
final class AccountSession {
  const AccountSession({
    required this.email,
    required this.userId,
    required this.token,
    this.ended = false,
  });

  final String email;
  final String userId;
  final String token;

  /// Whether the server signed it out: what is here still works, and waits.
  final bool ended;
}

/// A code that was asked for, for coming back to.
typedef AskedCode = ({String email, DateTime at});

/// Whose data is on the device, and what of it the account has.
///
/// The app's stores hold one person's data at a time: the account's, or while
/// nobody is signed in the device's own. The other is put aside here, whole,
/// as a list of items. So the app's stores, and an older version of the app,
/// need know nothing of accounts.
class AccountStore {
  AccountStore._(this._box, this._journal, this.data);

  // On users' devices: never rename any of these.
  static const _boxName = 'account';
  static const _journalBoxName = 'account_journal';
  static const _session = 'session';
  static const _rev = 'rev';
  static const _synced = 'synced';
  static const _asked = 'asked_code';
  static const _noteOff = 'goals_note_off';
  static const _aside = 'aside';
  static const _kept = 'kept:';
  static const _switching = 'switching';

  final Box<String> _box;
  final Journal _journal;
  final SavedData data;

  /// Hive must already be initialised, and the app's stores not read yet: a
  /// switch that the app was closed in the middle of is finished here.
  static Future<AccountStore> open(SavedData data) async {
    final store = AccountStore._(
      await Hive.openBox<String>(_boxName),
      Journal(await Hive.openBox<String>(_journalBoxName)),
      data,
    );
    await store._finishSwitch();
    if (store.session == null && store.aside.isNotEmpty) {
      // From an account that was deleted.
      await data.add(store.aside);
      await store._box.delete(_aside);
    }
    if (store.session != null && data.lostSome) {
      await store._journal.forgetLost(data);
      await store._box.delete(_rev);
    }
    return store;
  }

  /// One thing at a time: a switch must not meet a sync.
  Future<void> _last = Future.value();
  Future<T> _alone<T>(Future<T> Function() work) {
    final result = _last.then((_) => work());
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }

  static int get _now => DateTime.now().millisecondsSinceEpoch;

  // --- What it says ---

  AccountSession? get session {
    final json = _read(_session);
    return switch (json) {
      {
        'email': final String email,
        'userId': final String userId,
        'token': final String token,
      } =>
        AccountSession(
          email: email,
          userId: userId,
          token: token,
          ended: json['ended'] == true,
        ),
      _ => null,
    };
  }

  /// When all of it was last on the server.
  DateTime? get syncedAt => switch (int.tryParse(_box.get(_synced) ?? '')) {
    final ms? => DateTime.fromMillisecondsSinceEpoch(ms),
    null => null,
  };

  bool get hasUnsent => _journal.hasWaiting;

  /// The device's own data, put aside while somebody is signed in.
  List<SavedItem> get aside => _items(_aside);

  bool get goalsNoteOff => _box.containsKey(_noteOff);
  Future<void> turnGoalsNoteOff() => _box.put(_noteOff, '1');

  static const codeLasts = Duration(minutes: 15);

  AskedCode? get askedCode {
    if (_read(_asked) case {'email': final String email, 'at': final int ms}) {
      final at = DateTime.fromMillisecondsSinceEpoch(ms);
      if (DateTime.now().difference(at) < codeLasts)
        return (email: email, at: at);
    }
    return null;
  }

  Future<void> setAskedCode(String? email) => email == null
      ? _box.delete(_asked)
      : _box.put(_asked, jsonEncode({'email': email, 'at': _now}));

  Object? _read(String key) {
    final text = _box.get(key);
    if (text == null) return null;
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }

  List<SavedItem> _items(String key) => switch (_read(key)) {
    final List<dynamic> items => [
      for (final i in items) ?SavedItem.fromJson(i),
    ],
    {'items': final List<dynamic> items} => [
      for (final i in items) ?SavedItem.fromJson(i),
    ],
    _ => const [],
  };

  static String _sessionJson(SignedIn who, {bool ended = false}) => jsonEncode({
    'email': who.email,
    'userId': who.userId,
    'token': who.token,
    if (ended) 'ended': true,
  });

  // --- Signing in and out ---

  /// [who] signed in. What the device had is put [aside], unless it is theirs
  /// already.
  Future<void> signedIn(SignedIn who) => _alone(() async {
    final before = session;
    if (before?.userId == who.userId) {
      await _box.putAll({_session: _sessionJson(who)});
      return;
    }
    List<SavedItem> own;
    if (before == null) {
      own = data.all();
    } else if (before.email == who.email) {
      // The account was deleted and made again: what is here is nobody's.
      own = [...data.all(), ...aside];
    } else {
      await _keepUnsent(before);
      own = aside;
    }
    // Likewise what an account of this address, since deleted, didn't send.
    for (final key in [..._box.keys]) {
      if (key is! String || !key.startsWith(_kept)) continue;
      if (key == '$_kept${who.userId}') continue;
      if (_read(key) case {'email': final String email}
          when email == who.email) {
        own = [
          ...own,
          for (final i in _items(key))
            if (i.value != null) i,
        ];
        await _box.delete(key);
      }
    }
    await _box.putAll({
      if (own.isNotEmpty) _aside: jsonEncode(own),
      _session: _sessionJson(who),
      _switching: 'in',
    });
    await _finishSwitch();
  });

  /// Nobody is signed in any more: the device has its own data again. What
  /// the account didn't get is kept for when they sign in here again.
  Future<void> signOut() => _alone(() async {
    final who = session;
    if (who == null) return;
    await _keepUnsent(who);
    await _box.put(_switching, 'out');
    await _finishSwitch();
  });

  /// The account is gone. [keep] leaves what is here on the device, as its
  /// own.
  Future<void> deleted({required bool keep}) => _alone(() async {
    if (keep) {
      await _box.put(_switching, 'keep');
      await _finishSwitch();
      await data.add(aside);
      await _box.delete(_aside);
    } else {
      await _box.put(_switching, 'out');
      await _finishSwitch();
    }
  });

  /// The rest of a switch: every step can be done over.
  Future<void> _finishSwitch() async {
    final to = _box.get(_switching);
    if (to == null) return;
    await _journal.clear();
    if (to != 'keep') await data.clear();
    if (to == 'out') {
      for (final item in aside) {
        await data.write(item);
      }
    }
    await _box.deleteAll([
      _rev,
      _synced,
      if (to != 'in') _session,
      if (to == 'out') _aside,
      _switching,
    ]);
  }

  Future<void> _keepUnsent(AccountSession who) async {
    await _journal.note(data, _now);
    // Of one that ended nobody can say what the account still has.
    final unsent = who.ended
        ? [
            ...data.all(at: (kind, key) => _journal.of(kind, key)?.at ?? _now),
            for (final item in _waiting())
              if (item.value == null) item,
          ]
        : [..._waiting()];
    if (unsent.isEmpty) return;
    final key = '$_kept${who.userId}';
    // With what was kept before, when they left again before it was sent.
    final all = {
      for (final i in [..._items(key), ...unsent]) (i.kind, i.key): i,
    };
    await _box.put(
      key,
      jsonEncode({
        'email': who.email,
        'items': [...all.values],
      }),
    );
  }

  /// What the server hasn't had, as it is here now.
  Iterable<SavedItem> _waiting() sync* {
    final here = {for (final kind in data.kinds) kind.id: kind.read()};
    for (final (kind, key, entry) in _journal.waiting) {
      final value = here[kind]?[key]?.value;
      // Edited since it was noted, or of a kind this version doesn't have.
      if ((value == null) != (entry.sign == null)) continue;
      yield SavedItem(kind, key, value, entry.at);
    }
  }

  /// Adds what was put [aside] to the account.
  Future<void> addAside() => _alone(() async {
    await data.add(aside);
    await _box.delete(_aside);
    await _journal.note(data, _now);
  });

  // --- Syncing ---

  /// Notes the edits made since the last time, for the next [sync].
  Future<void> note() => _alone(() async {
    // Until the account's data came, what is here says nothing about it.
    if (session != null && _box.containsKey(_rev)) {
      await _journal.note(data, _now);
    }
  });

  /// Whether the account's data has come yet.
  bool get arrived => _box.containsKey(_rev);

  static const _page = 500;
  static const _mostChars = 1000000;
  static const _mostValue = 200000;
  static const _mostKey = 300;

  /// Sends the edits and gets the other devices'. [onChange] hears of what
  /// they change here.
  Future<void> sync(AccountApi api, {void Function()? onChange}) =>
      _alone(() async {
        final who = session;
        if (who == null || who.ended) return;
        try {
          var since = int.tryParse(_box.get(_rev) ?? '');
          if (since == null) {
            since = await _firstTime(api, who, onChange);
            await _box.put(_rev, '$since');
          }
          await _journal.note(data, _now);
          var sent = _toSend();
          while (true) {
            final got = await api.sync(who.token, since: since!, items: sent);
            // Made while the server was asked.
            await _journal.note(data, _now);
            for (final item in sent) {
              final entry = _journal.of(item.kind, item.key);
              if (entry != null && entry.waiting && entry.at == item.at) {
                await _journal.put(
                  item.kind,
                  item.key,
                  JournalEntry(entry.at, entry.sign),
                );
              }
            }
            if (await _apply(got.items)) onChange?.call();
            since = got.rev;
            await _box.put(_rev, '$since');
            sent = _toSend();
            if (!got.more && sent.isEmpty) break;
          }
          await _box.put(_synced, '$_now');
        } on AccountError catch (e) {
          if (e.code == AccountError.signedOut) {
            await _box.put(
              _session,
              _sessionJson((
                email: who.email,
                userId: who.userId,
                token: who.token,
              ), ended: true),
            );
          }
          rethrow;
        }
      });

  /// Gets all the account has before anything is sent: its settings win over
  /// the device's. Then what it didn't get from here the last time.
  Future<int> _firstTime(
    AccountApi api,
    AccountSession who,
    void Function()? onChange,
  ) async {
    var since = 0;
    while (true) {
      final got = await api.sync(who.token, since: since, items: const []);
      if (await _apply(got.items)) onChange?.call();
      since = got.rev;
      if (!got.more) break;
    }
    final key = '$_kept${who.userId}';
    final kept = _items(key);
    if (kept.isNotEmpty) {
      final newer = [
        for (final item in kept)
          if (item.at > (_journal.of(item.kind, item.key)?.at ?? -1)) item,
      ];
      if (await _apply(newer, waiting: true)) onChange?.call();
    }
    await _box.delete(key);
    return since;
  }

  List<SavedItem> _toSend() {
    final items = <SavedItem>[];
    var chars = 0;
    for (final item in _waiting()) {
      final value = item.value?.length ?? 0;
      // More than the server takes for one: it stays on the device.
      if (value > _mostValue || item.key.length > _mostKey) continue;
      chars += item.key.length + value + 60;
      if (items.length == _page || (items.isNotEmpty && chars > _mostChars)) {
        break;
      }
      items.add(item);
    }
    return items;
  }

  /// Saves [items] here, but for those edited here since; whether it changed
  /// anything.
  Future<bool> _apply(List<SavedItem> items, {bool waiting = false}) async {
    var changed = false;
    for (final kind in data.kinds) {
      final of = [
        for (final item in items)
          if (item.kind == kind.id &&
              !(_journal.of(kind.id, item.key)?.waiting ?? false))
            item,
      ];
      if (of.isEmpty) continue;
      final before = kind.read();
      for (final item in of) {
        if (before[item.key]?.value == item.value) continue;
        if (await data.write(item)) changed = true;
      }
      final after = kind.read();
      for (final item in of) {
        await _journal.put(
          kind.id,
          item.key,
          JournalEntry(item.at, after[item.key]?.sign, waiting: waiting),
        );
      }
    }
    return changed;
  }
}
