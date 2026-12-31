import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:passkeys_platform_interface/passkeys_platform_interface.dart';
import 'package:passkeys_platform_interface/types/types.dart';

import 'account_api.dart';
import 'browser_passkeys_stub.dart'
    if (dart.library.js_interop) 'browser_passkeys_web.dart';

final devicePasskeysProvider = Provider<DevicePasskeys>(
  (ref) => kIsWeb ? browserPasskeys() : const DevicePasskeys(),
);

/// Whether the device can sign in with a passkey: false until it says so. Asked
/// again by each page: a screen lock may have been set meanwhile.
final passkeysAvailableProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(devicePasskeysProvider).available(),
);

/// Whether passkeys can be used on a web build's page. They belong to
/// torahlearningtools.com, so a browser lets only pages there have them.
bool isPasskeyPage(Uri page) =>
    page.scheme == 'https' && page.host.endsWith('.torahlearningtools.com');

/// What the list of passkeys calls one made in a browser, by its [userAgent].
String browserDeviceName(String userAgent) {
  for (final (word, name) in const [
    ('iPhone', 'iPhone'),
    ('iPad', 'iPad'),
    ('Android', 'Android'),
    ('Windows', 'Windows'),
    ('Macintosh', 'Mac'),
    ('CrOS', 'Chromebook'),
    ('Linux', 'Linux'),
  ]) {
    if (userAgent.contains(word)) return name;
  }
  return 'Web';
}

/// The passkeys the phone keeps. What it is asked, and what it answers, is
/// WebAuthn's JSON, between it and the accounts server.
class DevicePasskeys {
  const DevicePasskeys();

  static PasskeysPlatform get _phone => PasskeysPlatform.instance;

  /// What the list of them calls one made here.
  String get name =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'iPhone' : 'Android';

  Future<bool> available() async {
    if (defaultTargetPlatform
        case != TargetPlatform.android && != TargetPlatform.iOS) {
      return false;
    }
    try {
      return switch (await _phone.getAvailability().timeout(
        const Duration(seconds: 5),
      )) {
        // Without a screen lock or Google's services there is nothing to keep
        // one, or to open it with.
        AvailabilityTypeAndroid(
          :final hasPasskeySupport,
          :final isUserVerifyingPlatformAuthenticatorAvailable,
        ) =>
          hasPasskeySupport &&
              (isUserVerifyingPlatformAuthenticatorAvailable ?? false),
        final other => other.hasPasskeySupport,
      };
    } on Object catch (e) {
      debugPrint('No passkeys here: $e');
      return false;
    }
  }

  /// Makes one; null when the listener didn't want to after all.
  Future<Map<String, dynamic>?> make(Map<String, dynamic> options) => _ask(
    () async =>
        (await _phone.register(RegisterRequestType.fromJson(options))).toJson(),
  );

  /// Has the listener choose one and unlock it; null when they don't.
  Future<Map<String, dynamic>?> use(Map<String, dynamic> options) => _ask(
    // By default only those the phone has by itself: with none, it says so
    // rather than show a QR code.
    () async =>
        (await _phone.authenticate(AuthenticateRequestType.fromJson(options)))
            .toJson(),
  );

  /// Tells the phone that the account has no such passkey any more, so that it
  /// stops offering it. Not every phone listens.
  Future<void> forget(String domain, String id) async {
    try {
      await _phone.signalUnknownCredential(
        SignalUnknownCredentialRequestType(
          relyingPartyId: domain,
          credentialId: id,
        ),
      );
    } on Object catch (e) {
      debugPrint('The passkey is still offered: $e');
    }
  }

  static Future<Map<String, dynamic>?> _ask(
    Future<Map<String, dynamic>> Function() ask,
  ) async {
    try {
      // One left open would refuse the next.
      await _phone.cancelCurrentAuthenticatorOperation();
      return await ask();
    } on PlatformException catch (e) {
      debugPrint('Passkey: ${e.code} ${e.message}');
      return switch (e.code) {
        'cancelled' || 'android-credential-not-authenticated' => null,
        'no-credentials-available' ||
        'android-no-credential' => throw const AccountError('passkey_none'),
        'exclude-credentials-match' => throw const AccountError(
          'passkey_exists',
        ),
        _ => throw const AccountError('passkey_failed'),
      };
    }
  }
}
