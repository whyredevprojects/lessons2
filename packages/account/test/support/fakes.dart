import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:account/account.dart';
import 'package:account/src/account_api.dart' show AccountError;
import 'package:account/src/device_passkeys.dart';
import 'package:account/src/saved_data.dart' show SavedItem;
import 'package:app_services/app_services.dart';
import 'package:app_shell/app_shell.dart' show HiveLanguageFilterStore;
import 'package:data_models/data_models.dart';
import 'package:goals/goals.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:text_goals/text_goals.dart' show HiveChapterMarksStore;

/// Both Workers, in memory, by the rules they keep.
class FakeServers {
  static const code = '123456';

  bool online = true;

  /// By token, the address signed in with it.
  final sessions = <String, String>{};

  /// By address, the account's id.
  final accounts = <String, String>{};

  /// By its id, the address of the account it signs in to.
  final passkeys = <String, String>{};

  /// Whether the sign-ins are recent enough to add one.
  var fresh = true;
  final _items = <String, Map<(String, String), Map<String, Object?>>>{};
  final _revs = <String, int>{};
  var _made = 0;

  /// What was asked, by path.
  final asked = <String>[];

  /// How many changes were sent, in all.
  var received = 0;
  int page = 500;

  /// Runs once, while the next sync is on its way back.
  Future<void> Function()? meanwhile;

  late final client = MockClient(_answer);
  AccountApi api() => AccountApi.forApp('emunas', client: client);

  Map<(String, String), Map<String, Object?>> itemsOf(String email) =>
      _items[accounts[email]] ?? const {};

  Future<http.Response> _answer(http.Request request) async {
    if (!online) throw http.ClientException('offline');
    final path = request.url.path;
    asked.add(path);
    final body = request.body.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;
    final token = request.headers['authorization']?.replaceFirst('Bearer ', '');
    final email = sessions[token];
    http.Response json(Map<String, Object?> body, [int status = 200]) =>
        http.Response.bytes(utf8.encode(jsonEncode(body)), status);
    http.Response signedIn(String email) {
      final token = 'token${++_made}';
      sessions[token] = email;
      return json({
        'email': email,
        'userId': accounts[email] ??= 'user${++_made}',
        'token': token,
      });
    }

    switch (path) {
      case '/api/code':
        return json({'ok': true});
      case '/api/passkeys/options' when body['purpose'] == 'sign-in':
        return json({
          'options': {'challenge': 'AAAA', 'rpId': 'torahlearningtools.com'},
          'ticket': 'ticket',
        });
      case '/api/passkeys/sign-in':
        final owner = passkeys[(body['response'] as Map)['id']];
        if (owner == null) return json({'error': 'passkey_unknown'}, 400);
        return signedIn(owner);
      case '/api/sign-in':
        if (body['code'] != code) {
          return json({'error': 'code_wrong', 'triesLeft': 4}, 400);
        }
        sessions.remove(token);
        fresh = true;
        return signedIn(body['email'] as String);
    }
    if (email == null) return json({'error': 'signed_out'}, 401);
    switch (path) {
      case '/api/account':
        return json({
          'email': email,
          'passkeys': [
            for (final MapEntry(:key, :value) in passkeys.entries)
              if (value == email) {'id': key, 'name': 'Android'},
          ],
          'devices': [
            {
              'id': 'a',
              'client': 'Emunas, Android',
              'lastUsed': '2026-12-01T00:00:00.000Z',
              'current': true,
            },
          ],
        });
      case '/api/passkeys/options':
        if (!fresh) return json({'error': 'not_fresh'}, 403);
        return json({
          'options': {
            'challenge': 'AAAA',
            'rp': {'id': 'torahlearningtools.com'},
          },
          'ticket': 'ticket',
        });
      case '/api/passkeys/add':
        if (!fresh) return json({'error': 'not_fresh'}, 403);
        passkeys[(body['response'] as Map)['id'] as String] = email;
        return json({'ok': true});
      case '/api/delete':
        if (body['code'] != code) return json({'error': 'code_expired'}, 400);
        _items.remove(accounts.remove(email));
        sessions.removeWhere((_, e) => e == email);
        return json({'ok': true});
      case '/api/auth/sign-out':
        sessions.remove(token);
        return json({'success': true});
      case '/v1/emunas/sync':
        final id = accounts[email]!;
        final all = _items[id] ??= {};
        final now = DateTime.now().millisecondsSinceEpoch;
        for (final item
            in (body['items'] as List).cast<Map<String, dynamic>>()) {
          received++;
          final key = (item['kind'] as String, item['key'] as String);
          final at = min(item['at'] as int, now);
          final rev = _revs[id] = (_revs[id] ?? 0) + 1;
          if (all[key] case final had? when (had['at']! as int) >= at) {
            all[key] = {...had, 'rev': rev};
            continue;
          }
          all[key] = {...item, 'at': at, 'rev': rev};
        }
        final since = body['since'] as int;
        final news = [
          for (final item in all.values)
            if ((item['rev']! as int) > since) item,
        ]..sort((a, b) => (a['rev']! as int).compareTo(b['rev']! as int));
        final more = news.length > page;
        final got = news.take(page).toList();
        final answer = json({
          'rev': more ? got.last['rev'] : _revs[id] ?? 0,
          'items': got,
          'more': more,
        });
        final during = meanwhile;
        meanwhile = null;
        await during?.call();
        return answer;
      default:
        return json({'ok': true});
    }
  }
}

/// A phone's passkeys: at most one, which it uses when asked, if [willing].
class FakePasskeys extends DevicePasskeys {
  String? kept;
  var willing = true;
  final forgotten = <String>[];

  /// Runs while the listener is asked to make one.
  void Function()? meanwhile;

  @override
  Future<bool> available() async => true;

  @override
  Future<Map<String, dynamic>?> make(Map<String, dynamic> options) async {
    meanwhile?.call();
    return willing ? {'id': kept = 'passkey'} : null;
  }

  @override
  Future<Map<String, dynamic>?> use(Map<String, dynamic> options) async {
    if (kept == null) throw const AccountError('passkey_none');
    return willing ? {'id': kept} : null;
  }

  @override
  Future<void> forget(String domain, String id) async => forgotten.add(id);
}

/// One device: its stores in a folder. Hive has one folder at a time, so of
/// two devices one is closed.
class Device {
  Device(this.servers, this.folder);

  static Device? _open;

  final FakeServers servers;
  final Directory folder;

  late LocalUserStateDataSource user;
  late HiveGoalStore goals;
  late HiveChapterMarksStore marks;
  late HiveLanguageFilterStore languages;
  late AccountStore account;
  late SavedData data;

  /// With [inMemory] nothing is written to files, whose real time a widget
  /// test doesn't wait for.
  Future<void> open({bool inMemory = false}) async {
    if (_open == this) return;
    await closeAll();
    if (inMemory) {
      // Whoever opens a box that is open gets that one.
      final none = Uint8List(0);
      await Hive.openBox<FavoriteItem>('favorites_v2', bytes: none);
      await Hive.openBox<RecentItem>('recents_v2', bytes: none);
      await Hive.openBox<PlaybackPositionItem>(
        'playback_positions',
        bytes: none,
      );
      await Hive.openBox<AppSettings>('app_settings', bytes: none);
      await Hive.openBox<CompletionItem>('completions', bytes: none);
      await Hive.openBox<int>('chapters_done', bytes: none);
      await Hive.openBox<List<dynamic>>('archive_languages', bytes: none);
      await Hive.openBox<bool>('lost_boxes', bytes: none);
      for (final name in ['goals', 'account', 'account_journal']) {
        await Hive.openBox<String>(name, bytes: none);
      }
    }
    user = await LocalUserStateDataSource.initWithPath(folder.path);
    goals = await HiveGoalStore.open();
    marks = await HiveChapterMarksStore.open();
    languages = await HiveLanguageFilterStore.open();
    data = SavedData(
      user: user,
      goals: goals,
      marks: marks,
      languages: languages,
    );
    account = await AccountStore.open(data);
    _open = this;
  }

  static Future<void> closeAll() async {
    if (_open == null) return;
    _open = null;
    await Hive.close();
  }

  Future<void> signIn(String email) async =>
      account.signedIn(await servers.api().signIn(email, FakeServers.code));

  Future<void> sync() => account.sync(servers.api());
}

Goal goalOf(
  String id, {
  String? name,
  List<GoalItem> items = const [GoalItem('c1', seconds: 60)],
  Set<String> sources = const {},
  DateTime? createdAt,
  DateTime? usedAt,
}) => Goal(
  id: id,
  name: name ?? id,
  kind: 'classes',
  items: items,
  createdAt: createdAt ?? DateTime(2026, 12),
  usedAt: usedAt ?? DateTime(2026, 12),
  sources: sources,
);

extension DeletedElsewhere on SavedItem {
  /// This, as another device deletes it now.
  SavedItem withoutValue() =>
      SavedItem(kind, key, null, DateTime.now().millisecondsSinceEpoch + 5);
}
