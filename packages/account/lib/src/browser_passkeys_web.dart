import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'account_api.dart';
import 'device_passkeys.dart';

DevicePasskeys browserPasskeys() => const _BrowserPasskeys();

/// Those that a browser has or finds: the computer's own, a password
/// manager's, a phone's.
class _BrowserPasskeys extends DevicePasskeys {
  const _BrowserPasskeys();

  static JSObject? get _type =>
      globalContext.getProperty<JSObject?>('PublicKeyCredential'.toJS);

  /// Those of its functions that `package:web` hasn't yet.
  static T _call<T extends JSAny>(String name, Map<String, dynamic> argument) =>
      _type!.callMethod<T>(name.toJS, argument.jsify());

  @override
  String get name => browserDeviceName(web.window.navigator.userAgent);

  @override
  Future<bool> available() async =>
      isPasskeyPage(Uri.base) &&
      (_type?.has('parseCreationOptionsFromJSON') ?? false) &&
      (_type?.has('parseRequestOptionsFromJSON') ?? false);

  @override
  Future<Map<String, dynamic>?> make(Map<String, dynamic> options) =>
      _ask(() async {
        final made = await web.window.navigator.credentials
            .create(
              web.CredentialCreationOptions(
                publicKey: _call('parseCreationOptionsFromJSON', options),
              ),
            )
            .toDart;
        return _answer(made, (from) {
          final response = from as web.AuthenticatorAttestationResponse;
          return {
            'attestationObject': _text(response.attestationObject),
            // Not every password manager's has it.
            if (from.has('getTransports'))
              'transports': [
                for (final t in response.getTransports().toDart) t.toDart,
              ],
          };
        });
      });

  @override
  Future<Map<String, dynamic>?> use(Map<String, dynamic> options) =>
      _ask(() async {
        final got = await web.window.navigator.credentials
            .get(
              web.CredentialRequestOptions(
                publicKey: _call('parseRequestOptionsFromJSON', options),
              ),
            )
            .toDart;
        return _answer(got, (from) {
          final response = from as web.AuthenticatorAssertionResponse;
          return {
            'authenticatorData': _text(response.authenticatorData),
            'signature': _text(response.signature),
            if (response.userHandle case final user?) 'userHandle': _text(user),
          };
        });
      });

  @override
  Future<void> forget(String domain, String id) async {
    // Not in every browser.
    if (!(_type?.has('signalUnknownCredential') ?? false)) return;
    try {
      await _call<JSPromise>('signalUnknownCredential', {
        'rpId': domain,
        'credentialId': id,
      }).toDart;
    } on Object catch (e) {
      debugPrint('The passkey is still offered: $e');
    }
  }

  /// The answer's JSON, put together here: its own `toJSON` fails in what some
  /// password managers answer with.
  static Map<String, dynamic>? _answer(
    web.Credential? credential,
    Map<String, dynamic> Function(web.AuthenticatorResponse) rest,
  ) {
    if (credential == null) return null;
    final made = credential as web.PublicKeyCredential;
    return {
      'id': made.id,
      'rawId': _text(made.rawId),
      'type': made.type,
      'clientExtensionResults': <String, dynamic>{},
      'response': {
        'clientDataJSON': _text(made.response.clientDataJSON),
        ...rest(made.response),
      },
    };
  }

  static String _text(JSArrayBuffer bytes) =>
      base64Url.encode(Uint8List.view(bytes.toDart)).replaceAll('=', '');

  static Future<Map<String, dynamic>?> _ask(
    Future<Map<String, dynamic>?> Function() ask,
  ) async {
    try {
      return await ask();
    } on Object catch (e) {
      debugPrint('Passkey: $e');
      return switch (_nameOf(e)) {
        // Closed, or none was found: a browser doesn't tell a page which.
        'NotAllowedError' || 'AbortError' => null,
        'InvalidStateError' => throw const AccountError('passkey_exists'),
        _ => throw const AccountError('passkey_failed'),
      };
    }
  }

  static String? _nameOf(Object error) {
    try {
      return (error as JSObject).getProperty<JSString?>('name'.toJS)?.toDart;
    } on Object {
      return null; // not the browser's
    }
  }
}
