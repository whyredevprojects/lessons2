import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether links in our emails open this app: never its web version.
bool get opensLinks =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// The links that opened the app, that which started it among them: the
/// plugin keeps those from before the first listener.
final openedLinksProvider = Provider<Stream<Uri>>(
  (ref) => opensLinks ? AppLinks().uriLinkStream : const Stream.empty(),
);

/// The "Sign in" button of an email: the address and the code sent to it.
@immutable
final class SignInLink {
  const SignInLink({required this.email, required this.code});

  final String email;
  final String code;

  @override
  bool operator ==(Object other) =>
      other is SignInLink && other.email == email && other.code == code;

  @override
  int get hashCode => Object.hash(email, code);

  /// Null for any other link. Each app has a path of its own on the
  /// [accounts] site, `appLinkPath` in its repository.
  static SignInLink? parse(
    Uri link, {
    required Uri accounts,
    required String app,
  }) {
    if (link.scheme != 'https' || link.host != accounts.host) return null;
    if (link.path != '/app/$app/sign-in') return null;
    try {
      return switch (Uri.splitQueryString(link.fragment)) {
        {'e': final email, 'c': final code}
            when email.isNotEmpty && RegExp(r'^\d{6}$').hasMatch(code) =>
          SignInLink(email: email, code: code),
        _ => null,
      };
    } on ArgumentError {
      // Broken escapes. A FormatException is not one.
      return null;
    } on FormatException {
      return null;
    }
  }
}

final signInLinksProvider = Provider<SignInLinks>((ref) => SignInLinks());

/// Hands a link that was opened to a sign-in page.
class SignInLinks {
  final _pages = <bool Function(SignInLink)>[];
  SignInLink? _waiting;

  /// Gives it to a page that is showing; false when there is none, and then
  /// the next one to open [take]s it.
  bool give(SignInLink link) {
    if (_pages.reversed.any((page) => page(link))) return true;
    // One is on its way to a page already: the newer goes there.
    final opening = _waiting != null;
    _waiting = link;
    return opening;
  }

  SignInLink? take() {
    final link = _waiting;
    _waiting = null;
    return link;
  }

  /// [page] says whether it is showing, and so took the link.
  void add(bool Function(SignInLink) page) => _pages.add(page);
  void remove(bool Function(SignInLink) page) => _pages.remove(page);
}
