import 'dart:async';
import 'dart:math';

import 'package:app_core/app_core.dart'
    show interfaceLanguageProvider, playbackProvider;
import 'package:app_shell/app_shell.dart'
    show hiddenLanguagesProvider, opensLinks;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goals/goals.dart' show goalsProvider, playingGoalProvider;
import 'package:text_goals/text_goals.dart' show chapterMarksProvider;

import 'account_api.dart';
import 'account_store.dart';
import 'device_passkeys.dart';
import 'sign_in_links.dart';
import 'other_tabs_stub.dart'
    if (dart.library.js_interop) 'other_tabs_web.dart';

/// What [accountProvider] works with.
final accountStoreProvider = Provider<AccountStore>(
  (ref) => throw UnimplementedError('accountOverrides'),
);
final accountApiProvider = Provider<AccountApi>(
  (ref) => throw UnimplementedError('accountOverrides'),
);

/// The app's name, as the sign-in page says it.
final accountAppNameProvider = Provider<String>((ref) => '');

/// The app's link to its privacy policy, for the sign-in page.
final accountPrivacyProvider = Provider<Widget?>((ref) => null);

enum SyncStatus { idle, syncing, offline, failed }

@immutable
final class AccountState {
  const AccountState({
    this.session,
    this.sync = SyncStatus.idle,
    this.syncedAt,
    this.aside = const {},
    this.goalsNoteOff = false,
  });

  /// Who is signed in; null for nobody.
  final AccountSession? session;
  final SyncStatus sync;

  /// When all of it was last on the server.
  final DateTime? syncedAt;

  /// How much of each kind the device has of its own, that the account
  /// doesn't: `SavedKind`s by id. Only while somebody is signed in.
  final Map<String, int> aside;

  /// Whether the listener dismissed the line on the Goals tab.
  final bool goalsNoteOff;
}

final accountProvider = NotifierProvider<AccountNotifier, AccountState>(
  AccountNotifier.new,
);

/// The token to send another server of ours as `Authorization: Bearer`; null
/// while nobody is signed in, and once the server ended their session.
final accountTokenProvider = Provider<String?>(
  (ref) => ref.watch(
    accountProvider.select(
      (a) => (a.session?.ended ?? true) ? null : a.session?.token,
    ),
  ),
);

/// Who is signed in, and the syncing of what they save: soon after an edit, as
/// the app starts and comes back, and again after a failure.
class AccountNotifier extends Notifier<AccountState> {
  static const _afterEdit = Duration(seconds: 3);

  /// While a class plays its place is saved every few seconds.
  static const _afterPlace = Duration(seconds: 30);
  static const _mostWait = Duration(minutes: 30);

  AccountStore get _store => ref.read(accountStoreProvider);
  AccountApi get _api => ref.read(accountApiProvider);
  String get _language => ref.read(interfaceLanguageProvider).code;

  Timer? _soon;
  DateTime? _soonAt;
  Timer? _retry;
  var _failures = 0;
  Future<void>? _syncing;

  @override
  AccountState build() {
    final store = ref.watch(accountStoreProvider);
    final subs = [
      for (final edits in store.data.edits)
        edits.listen((_) => _syncIn(_afterEdit)),
      store.data.user.placeEdits.listen((_) => _syncIn(_afterPlace)),
    ];
    final life = AppLifecycleListener(
      onResume: () => unawaited(sync()),
      // An edit just made is noted, with its time, and sent if there is time.
      onHide: () => unawaited(sync()),
    );
    ref
      ..onDispose(onOtherTab())
      ..onDispose(() {
        for (final sub in subs) {
          unawaited(sub.cancel());
        }
        life.dispose();
        _soon?.cancel();
        _retry?.cancel();
      });
    Timer.run(() {
      if (ref.mounted) unawaited(sync());
    });
    return _read();
  }

  AccountState _read({SyncStatus sync = SyncStatus.idle}) {
    final session = _store.session;
    final aside = <String, int>{};
    if (session != null) {
      for (final item in _store.aside) {
        aside[item.kind] = (aside[item.kind] ?? 0) + 1;
      }
    }
    return AccountState(
      session: session,
      sync: sync,
      syncedAt: session == null ? null : _store.syncedAt,
      aside: aside,
      goalsNoteOff: _store.goalsNoteOff,
    );
  }

  void _syncIn(Duration wait) {
    if (_store.session == null) return;
    final at = DateTime.now().add(wait);
    if (_soonAt case final sooner? when sooner.isBefore(at)) return;
    _soonAt = at;
    _soon?.cancel();
    _soon = Timer(wait, () {
      _soonAt = null;
      // One under way may be past what was edited last.
      _syncing == null ? unawaited(sync()) : _syncIn(_afterEdit);
    });
  }

  /// Syncs now; never throws ([AccountState.sync] says how it went).
  Future<void> sync() =>
      _syncing ??= _sync().whenComplete(() => _syncing = null);

  Future<void> _sync() async {
    _soon?.cancel();
    _soonAt = null;
    _retry?.cancel();
    final session = _store.session;
    if (session == null) return;
    if (session.ended) return _store.note();
    state = _read(sync: SyncStatus.syncing);
    var status = SyncStatus.idle;
    try {
      await _store.sync(_api, onChange: _reload);
      _failures = 0;
    } on Object catch (e) {
      if (!ref.mounted) return;
      final code = e is AccountError ? e.code : null;
      if (code == null) debugPrint('Syncing failed: $e');
      status = switch (code) {
        AccountError.signedOut || AccountError.stopped => SyncStatus.idle,
        AccountError.offline => SyncStatus.offline,
        _ => SyncStatus.failed,
      };
      if (status != SyncStatus.idle) {
        final wait = Duration(minutes: 1 << min(_failures++, 5));
        _retry = Timer(
          wait > _mostWait ? _mostWait : wait,
          () => unawaited(sync()),
        );
      }
    }
    if (ref.mounted) state = _read(sync: status);
  }

  /// The app's lists that read their stores only once.
  void _reload() {
    if (!ref.mounted) return;
    ref
      ..invalidate(goalsProvider)
      ..invalidate(playingGoalProvider)
      ..invalidate(chapterMarksProvider)
      ..invalidate(hiddenLanguagesProvider);
  }

  // --- Signing in ---

  AskedCode? get askedCode => _store.askedCode;

  /// Whether to open the page for the code by itself, true once for each code.
  bool takeReopening() => _store.takeReopening();

  Future<void> sendCode(String email) async {
    await _api.sendCode(email, language: _language, link: opensLinks);
    await _store.setAskedCode(email);
    await _store.forgetUsedLinks();
  }

  Future<void> forgetAskedCode() => _store.setAskedCode(null);

  Future<void> signIn(String email, String code) async =>
      _signedIn(await _api.signIn(email, code));

  /// The [link] in an email that opened the app, or null for any other.
  SignInLink? signInLink(Uri link) =>
      SignInLink.parse(link, accounts: _api.accounts, app: _api.app);

  /// Whether this device asked for the code in [link], and so can use it with
  /// no question. Somebody else's could have been sent to put the listener's
  /// data in their account.
  bool askedFor(SignInLink link) =>
      askedCode?.email.toLowerCase() == link.email.toLowerCase();

  Future<void> signInWithLink(SignInLink link) async {
    final who = await _api.signIn(link.email, link.code);
    await useUpLink(link);
    await _signedIn(who);
  }

  static String _idOf(SignInLink link) => '${link.email} ${link.code}';

  /// It is done with: signed in with, dead, or not wanted.
  Future<void> useUpLink(SignInLink link) => _store.addUsedLink(_idOf(link));
  bool isUsedUp(SignInLink link) => _store.usedLinks.contains(_idOf(link));

  /// False when the listener thought better of it.
  Future<bool> signInWithPasskey() async {
    final phone = ref.read(devicePasskeysProvider);
    final (:options, :ticket) = await _api.passkeyQuestion();
    final answer = await phone.use(options);
    if (answer == null) return false;
    final SignedIn who;
    try {
      who = await _api.signInWithPasskey(ticket, answer);
    } on AccountError catch (e) {
      if (e.code == 'passkey_unknown') {
        unawaited(
          phone.forget(options['rpId'] as String, answer['id'] as String),
        );
      }
      rethrow;
    }
    await _signedIn(who);
    return true;
  }

  Future<void> _signedIn(SignedIn who) async {
    // Somebody else is signed out as ever, their last edits sent.
    if (_store.session case final other?
        when other.userId != who.userId && other.email != who.email) {
      await signOut();
    }
    final before = _store.session?.userId;
    if (before != who.userId) {
      // Of whoever was signed in until now. With nobody signed in, what plays
      // goes on: it is the one signing in who hears it.
      await _stopPlayer(evenPlaying: before != null);
    }
    await _store.signedIn(who);
    await _store.setAskedCode(null);
    if (before != who.userId) tellOtherTabs();
    _reload();
    _failures = 0;
    state = _read();
    // One begun before is about whoever was here then.
    await _syncing;
    await sync();
  }

  /// Adds the device's own data to the account; throws when the account's
  /// isn't here yet to add it to.
  Future<void> addAside() async {
    if (!_store.arrived) await sync();
    if (!_store.arrived) {
      throw AccountError(
        state.sync == SyncStatus.offline ? AccountError.offline : 'server',
      );
    }
    await _store.addAside();
    _reload();
    state = _read();
    unawaited(sync());
  }

  // --- The account ---

  bool get hasUnsent => _store.hasUnsent;

  /// The class in the player keeps saving its place, and that belongs to the
  /// data that is leaving.
  Future<void> _stopPlayer({bool evenPlaying = true}) async {
    final playback = ref.read(playbackProvider);
    if (playback.currentLecture == null) return;
    if (playback.isPlaying && !evenPlaying) return;
    try {
      await ref.read(playbackProvider.notifier).stop();
    } on Object catch (e) {
      // It keeps nobody from signing out.
      debugPrint('Stopping the player failed: $e');
    }
  }

  /// How long signing out waits for the last edits to be sent; they are kept
  /// when they aren't.
  static const _lastSync = Duration(seconds: 5);

  Future<void> signOut() async {
    final session = _store.session;
    if (session == null) return;
    await _stopPlayer();
    if (!session.ended) {
      // After one under way, which may be past the last edits.
      Future<void> send() async {
        await _syncing;
        await _store.note();
        if (_store.hasUnsent) await sync();
      }

      await send().timeout(_lastSync, onTimeout: () {});
    }
    await _store.signOut();
    tellOtherTabs();
    _reload();
    state = _read();
    // Only so that the server forgets it: here it is gone.
    _api.signOut(session.token).ignore();
  }

  Future<AccountDetails> details() => _asked((t) => _api.details(t));
  Future<void> signOutDevice(String id) =>
      _asked((t) => _api.signOutDevice(t, id));
  Future<void> removePasskey(String id) =>
      _asked((t) => _api.removePasskey(t, id));

  /// Makes a passkey here and adds it to the account; false when the
  /// listener thought better of it. Throws `not_fresh` when they signed in too
  /// long ago to add one, until [confirm].
  Future<bool> addPasskey() => _asked((token) async {
    final (:options, :ticket) = await _api.passkeyQuestion(token: token);
    final phone = ref.read(devicePasskeysProvider);
    final answer = await phone.make(options);
    if (answer == null) return false;
    try {
      await _api.addPasskey(token, ticket, answer, name: phone.name);
    } on AccountError catch (e) {
      // After anything else it may have been added all the same.
      if (e.code != AccountError.offline && e.code != 'server') {
        unawaited(
          phone.forget(
            (options['rp'] as Map)['id'] as String,
            answer['id'] as String,
          ),
        );
      }
      rethrow;
    }
    return true;
  });

  /// Emails whoever is signed in a code, for [confirm].
  Future<void> sendConfirmCode() => _asked(
    (t) => _api.sendCode(_store.session!.email, language: _language, token: t),
  );

  /// Signs in anew, as the same.
  Future<void> confirm(String code) async => _signedIn(
    await _asked((t) => _api.signIn(_store.session!.email, code, token: t)),
  );

  Future<void> sendDeleteCode() =>
      _asked((t) => _api.sendDeleteCode(t, language: _language));

  Future<void> deleteAccount(String code, {required bool keep}) async {
    await _asked((t) => _api.deleteAccount(t, code, language: _language));
    if (!keep) await _stopPlayer();
    await _store.deleted(keep: keep);
    tellOtherTabs();
    _reload();
    state = _read();
  }

  Future<T> _asked<T>(Future<T> Function(String token) ask) async {
    final token = _store.session?.token;
    if (token == null) throw const AccountError(AccountError.signedOut);
    try {
      return await ask(token);
    } on AccountError catch (e) {
      // Finds out the same, and says so on the page.
      if (e.code == AccountError.signedOut) unawaited(sync());
      rethrow;
    }
  }

  Future<void> turnGoalsNoteOff() async {
    await _store.turnGoalsNoteOff();
    state = _read(sync: state.sync);
  }
}
