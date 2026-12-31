import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'saved_data.dart';

/// Why a server didn't do what it was asked.
final class AccountError implements Exception {
  const AccountError(this.code, {this.triesLeft, this.retryAfter});

  static const offline = 'offline';
  static const signedOut = 'signed_out';

  /// Ended here, by signing out or in meanwhile.
  static const stopped = 'stopped';

  /// The server's word for it, or one of those above.
  final String code;
  final int? triesLeft;
  final Duration? retryAfter;

  @override
  String toString() => 'AccountError($code)';
}

/// Who is signed in, from the moment they are.
typedef SignedIn = ({String email, String userId, String token});

/// What another device's changes come with.
typedef SyncChanges = ({int rev, List<SavedItem> items, bool more});

/// What a phone is asked about a passkey, and what its answer goes back with.
typedef PasskeyQuestion = ({Map<String, dynamic> options, String ticket});

typedef AccountPasskey = ({String id, String? name, DateTime? addedAt});
typedef AccountDevice = ({
  String id,
  String client,
  DateTime? lastUsed,
  bool current,
});
typedef AccountDetails = ({
  List<AccountPasskey> passkeys,
  List<AccountDevice> devices,
});

/// Whether a web build at the address [page] is for trying things out, and so
/// uses the staging servers: a pull request's preview, the archive app's
/// staging site, or one run on a developer's computer.
bool isStagingPage(Uri page) => switch (page.host) {
  'localhost' || 'app-staging.shiurim.torahlearningtools.com' => true,
  final host => host.endsWith('.lessons2.pages.dev'),
};

/// The accounts Worker (sign-in) and the shiurim API (what is saved), both in
/// the torahlearningtools repository.
class AccountApi {
  AccountApi({
    required this.app,
    required this.accounts,
    required this.shiurim,
    http.Client? client,
  }) : _http = client ?? http.Client();

  /// The servers for where the app runs: previews of the web builds, and one
  /// run on a developer's computer, use the staging ones, which have no one's
  /// real data.
  factory AccountApi.forApp(String app, {Uri? page, http.Client? client}) {
    final staging = isStagingPage(page ?? Uri.base);
    return AccountApi(
      app: app,
      client: client,
      accounts: Uri.https(
        '${staging ? 'accounts-staging' : 'accounts'}.torahlearningtools.com',
      ),
      shiurim: Uri.https(
        '${staging ? 'api-staging' : 'api'}.shiurim.torahlearningtools.com',
      ),
    );
  }

  /// The app's id on the servers.
  final String app;
  final Uri accounts;
  final Uri shiurim;
  final http.Client _http;

  static const _wait = Duration(seconds: 25);

  /// With a [token], for whoever is signed in to confirm that it is them.
  /// With [link], the email has a button too, that opens this app.
  Future<void> sendCode(
    String email, {
    required String language,
    String? token,
    bool link = false,
  }) => _send(
    accounts.resolve('/api/code'),
    token: token,
    body: {
      'email': email,
      'app': app,
      'lang': language,
      'purpose': token == null ? 'sign-in' : 'confirm',
      if (link) 'link': true,
    },
  );

  /// The new session is instead of [token]'s, if there is one.
  Future<SignedIn> signIn(String email, String code, {String? token}) async =>
      _signedIn(
        await _send(
          accounts.resolve('/api/sign-in'),
          token: token,
          body: {'email': email, 'code': code},
        ),
      );

  static SignedIn _signedIn(Map<String, dynamic> json) => switch (json) {
    {
      'email': final String email,
      'userId': final String userId,
      'token': final String token,
    } =>
      (email: email, userId: userId, token: token),
    _ => throw const AccountError('server'),
  };

  /// What to ask the phone's passkeys: to make one for who is signed in with
  /// [token], or without it to sign in with one.
  Future<PasskeyQuestion> passkeyQuestion({String? token}) async {
    final json = await _send(
      accounts.resolve('/api/passkeys/options'),
      token: token,
      body: {'purpose': token == null ? 'sign-in' : 'add'},
    );
    return switch (json) {
      {
        'options': final Map<String, dynamic> options,
        'ticket': final String ticket,
      } =>
        (options: options, ticket: ticket),
      _ => throw const AccountError('server'),
    };
  }

  Future<SignedIn> signInWithPasskey(
    String ticket,
    Map<String, dynamic> answer,
  ) async => _signedIn(
    await _send(
      accounts.resolve('/api/passkeys/sign-in'),
      body: {'ticket': ticket, 'response': answer},
    ),
  );

  Future<void> addPasskey(
    String token,
    String ticket,
    Map<String, dynamic> answer,
  ) => _send(
    accounts.resolve('/api/passkeys/add'),
    token: token,
    body: {
      'ticket': ticket,
      'response': answer,
      // What the list of them calls it.
      'name': _platform == 'ios' ? 'iPhone' : 'Android',
    },
  );

  Future<void> signOut(String token) => _send(
    accounts.resolve('/api/auth/sign-out'),
    token: token,
    body: const {},
  );

  Future<AccountDetails> details(String token) async {
    final json = await _send(accounts.resolve('/api/account'), token: token);
    DateTime? time(Object? at) =>
        at is String ? DateTime.tryParse(at)?.toLocal() : null;
    return (
      passkeys: [
        for (final p in json['passkeys'] as List? ?? const [])
          if (p case {'id': final String id})
            (id: id, name: p['name'] as String?, addedAt: time(p['createdAt'])),
      ],
      devices: [
        for (final d in json['devices'] as List? ?? const [])
          if (d case {'id': final String id, 'client': final String client})
            (
              id: id,
              client: client,
              lastUsed: time(d['lastUsed']),
              current: d['current'] == true,
            ),
      ],
    );
  }

  Future<void> signOutDevice(String token, String id) => _send(
    accounts.resolve('/api/devices/sign-out'),
    token: token,
    body: {'id': id},
  );

  Future<void> removePasskey(String token, String id) => _send(
    accounts.resolve('/api/passkeys/remove'),
    token: token,
    body: {'id': id},
  );

  Future<void> sendDeleteCode(String token, {required String language}) =>
      _send(
        accounts.resolve('/api/delete/code'),
        token: token,
        body: {'lang': language},
      );

  Future<void> deleteAccount(
    String token,
    String code, {
    required String language,
  }) => _send(
    accounts.resolve('/api/delete'),
    token: token,
    body: {'code': code, 'lang': language},
  );

  /// Sends [items], and gets what changed after [since], theirs among it.
  Future<SyncChanges> sync(
    String token, {
    required int since,
    required List<SavedItem> items,
  }) async {
    final json = await _send(
      shiurim.resolve('/v1/$app/sync'),
      token: token,
      body: {'since': since, 'items': items},
    );
    return switch (json) {
      {'rev': final num rev, 'items': final List<dynamic> items} => (
        rev: rev.toInt(),
        items: [for (final i in items) ?SavedItem.fromJson(i)],
        more: json['more'] == true,
      ),
      _ => throw const AccountError('server'),
    };
  }

  static String get _platform {
    if (kIsWeb) return 'web';
    return defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
  }

  Future<Map<String, dynamic>> _send(
    Uri url, {
    String? token,
    Map<String, Object?>? body,
  }) async {
    final headers = {
      if (body != null) 'content-type': 'application/json',
      if (token != null) 'authorization': 'Bearer $token',
      // How the account's list of devices names this one.
      if (url.host == accounts.host) 'x-tlt-client': '$app/$_platform',
    };
    final http.Response response;
    try {
      response =
          await (body == null
                  ? _http.get(url, headers: headers)
                  : _http.post(url, headers: headers, body: jsonEncode(body)))
              .timeout(_wait);
    } on Exception {
      throw const AccountError(AccountError.offline);
    }
    Object? json;
    try {
      json = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      // Not from the server (a Wi-Fi's sign-in page, say), or cut off.
    }
    if (response.statusCode == 200 && json is Map<String, dynamic>) return json;
    if (json case {'error': final String code}) {
      throw AccountError(
        code,
        triesLeft: switch (json['triesLeft']) {
          final num n => n.toInt(),
          _ => null,
        },
        retryAfter: switch (json['retryAfterSec']) {
          final num n => Duration(seconds: n.ceil()),
          _ => null,
        },
      );
    }
    throw const AccountError('server');
  }
}
