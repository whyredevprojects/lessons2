import 'package:account/src/account_api.dart';
import 'package:account/src/device_passkeys.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:passkeys_platform_interface/passkeys_platform_interface.dart';
import 'package:passkeys_platform_interface/types/types.dart';

class _Phone extends PasskeysPlatform {
  _Phone(this.availability);

  final AvailabilityType availability;
  String? error;
  RegisterRequestType? made;
  AuthenticateRequestType? used;

  @override
  Future<AvailabilityType> getAvailability() async => availability;

  @override
  Future<void> cancelCurrentAuthenticatorOperation() async {}

  @override
  Future<RegisterResponseType> register(RegisterRequestType request) async {
    made = request;
    if (error case final code?) throw PlatformException(code: code);
    return const RegisterResponseType(
      id: 'id',
      rawId: 'id',
      clientDataJSON: 'data',
      attestationObject: 'made',
      transports: ['internal', 'hybrid'],
    );
  }

  @override
  Future<AuthenticateResponseType> authenticate(
    AuthenticateRequestType request,
  ) async {
    used = request;
    if (error case final code?) throw PlatformException(code: code);
    return const AuthenticateResponseType(
      id: 'id',
      rawId: 'id',
      clientDataJSON: 'data',
      authenticatorData: 'auth',
      signature: 'signed',
      userHandle: 'user',
    );
  }
}

AvailabilityTypeAndroid _android({bool lock = true}) => AvailabilityTypeAndroid(
  hasPasskeySupport: true,
  isNative: true,
  isUserVerifyingPlatformAuthenticatorAvailable: lock,
);

/// What the accounts server sends, as better-auth makes it.
const _make = <String, dynamic>{
  'challenge': 'Y2hhbGxlbmdl',
  'rp': {'name': 'Torah Learning Tools', 'id': 'torahlearningtools.com'},
  'user': {'id': 'dXNlcg', 'name': 'a@x.com', 'displayName': 'a@x.com'},
  'pubKeyCredParams': [
    {'alg': -8, 'type': 'public-key'},
    {'alg': -7, 'type': 'public-key'},
  ],
  'timeout': 60000,
  'attestation': 'none',
  'excludeCredentials': [
    {
      'id': 'b2xk',
      'type': 'public-key',
      'transports': ['internal'],
    },
  ],
  'authenticatorSelection': {
    'residentKey': 'required',
    'userVerification': 'required',
    'requireResidentKey': true,
  },
  'extensions': {'credProps': true},
};
const _use = <String, dynamic>{
  'rpId': 'torahlearningtools.com',
  'challenge': 'Y2hhbGxlbmdl',
  'timeout': 60000,
  'userVerification': 'required',
};

void main() {
  const passkeys = DevicePasskeys();
  _Phone phone([AvailabilityType? has]) =>
      PasskeysPlatform.instance = _Phone(has ?? _android());

  test('are for pages of the domain they belong to', () {
    bool may(String page) => isPasskeyPage(Uri.parse(page));
    expect(may('https://app.shiurim.torahlearningtools.com/#/account'), isTrue);
    expect(may('https://app-staging.shiurim.torahlearningtools.com/'), isTrue);
    expect(may('https://archive-pr-1.lessons2.pages.dev/'), isFalse);
    expect(may('https://eviltorahlearningtools.com/'), isFalse);
    expect(may('http://localhost:8080/'), isFalse);
  });

  test('made in a browser are called by the device', () {
    const mac = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)';
    const android = 'Mozilla/5.0 (Linux; Android 16; K)';
    expect(browserDeviceName(mac), 'Mac');
    expect(browserDeviceName(android), 'Android');
    expect(browserDeviceName('?'), 'Web');
  });

  test('are there for a phone with a screen lock', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    phone();
    expect(await passkeys.available(), isTrue);
    phone(_android(lock: false));
    expect(await passkeys.available(), isFalse);
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    expect(await passkeys.available(), isFalse);
  });

  test('pass on what the server asks and the phone answers', () async {
    final p = phone();
    expect(await passkeys.make(_make), {
      'id': 'id',
      'rawId': 'id',
      'type': 'public-key',
      'response': {
        'clientDataJSON': 'data',
        'attestationObject': 'made',
        'transports': ['internal', 'hybrid'],
      },
      'clientExtensionResults': <String, dynamic>{},
    });
    expect(p.made!.relyingParty.id, 'torahlearningtools.com');
    expect(p.made!.excludeCredentials.single.id, 'b2xk');
    expect(p.made!.authSelectionType!.userVerification, 'required');
    expect((await passkeys.use(_use))!['response'], {
      'clientDataJSON': 'data',
      'authenticatorData': 'auth',
      'signature': 'signed',
      'userHandle': 'user',
    });
    expect(p.used!.preferImmediatelyAvailableCredentials, isTrue);
  });

  test('say why not, and nothing of a listener who thought again', () async {
    final p = phone();
    for (final (code, said) in [
      ('android-no-credential', 'passkey_none'),
      ('no-credentials-available', 'passkey_none'),
      ('exclude-credentials-match', 'passkey_exists'),
      ('domain-not-associated', 'passkey_failed'),
    ]) {
      p.error = code;
      await expectLater(
        passkeys.make(_make),
        throwsA(isA<AccountError>().having((e) => e.code, 'code', said)),
      );
    }
    p.error = 'cancelled';
    expect(await passkeys.use(_use), isNull);
  });
}
