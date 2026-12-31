import 'dart:async';

import 'package:app_shell/app_shell.dart' show opensLinks;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show TestKeys;

import '../account_api.dart';
import '../account_notifier.dart';
import '../account_store.dart';
import '../device_passkeys.dart';
import '../email_address.dart';
import '../sign_in_links.dart';
import 'account_scaffold.dart';
import 'code_entry.dart';

/// An email address, then the code sent to it, or the link in the same email.
class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key, this.onDone});

  /// In place of going back where it was opened from.
  final VoidCallback? onDone;

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  late final _email = TextEditingController();
  final _focus = FocusNode();

  /// The code being waited for; null while an address is asked for.
  AskedCode? _asked;
  String? _error;
  String? _meant;
  var _sending = false;

  /// While the phone asks for a finger or a face.
  var _opening = false;
  String? _passkeyError;

  /// One that was opened, until it is used or left.
  SignInLink? _link;
  var _linkAsks = false;
  var _linking = false;
  var _linkDead = false;

  /// One opened while [_link] is tried.
  SignInLink? _nextLink;
  String? _linkError;

  late final SignInLinks _links = ref.read(signInLinksProvider);

  @override
  void initState() {
    super.initState();
    _links.add(_opened);
    if (_links.take() case final link?) _use(link);
    _asked = ref.read(accountProvider.notifier).askedCode;
    _email.text =
        _asked?.email ?? ref.read(accountProvider).session?.email ?? '';
  }

  @override
  void dispose() {
    _links.remove(_opened);
    _email.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    final email = emailAddress(_email.text);
    if (email == null) {
      setState(() {
        _error = context.l10n.accountEmailInvalid;
        _meant = null;
      });
      focusAgain(_focus);
      return;
    }
    final meant = likelyMeant(email);
    if (meant != null && meant != _meant) {
      // Asked once: sending again sends as typed.
      setState(() {
        _meant = meant;
        _error = null;
      });
      focusAgain(_focus);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
      _meant = null;
    });
    try {
      await ref.read(accountProvider.notifier).sendCode(email);
      if (mounted) {
        setState(() => _asked = (email: email, at: DateTime.now()));
      }
    } on Object catch (e) {
      if (mounted) setState(() => _error = errorWords(e, context.l10n));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _signIn(String code) async {
    final email = _asked!.email;
    final notifier = ref.read(accountProvider.notifier);
    await notifier.signIn(email, code);
    TextInput.finishAutofillContext();
    if (mounted) _done();
  }

  Future<void> _usePasskey() async {
    if (_opening || _sending) return;
    setState(() {
      _opening = true;
      _passkeyError = null;
    });
    try {
      final yes = await ref.read(accountProvider.notifier).signInWithPasskey();
      if (yes && mounted) return _done();
    } on Object catch (e) {
      if (mounted) setState(() => _passkeyError = errorWords(e, context.l10n));
    }
    if (mounted) setState(() => _opening = false);
  }

  /// A link opened while this page is there.
  bool _opened(SignInLink link) {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    if (!_linking) {
      setState(() => _use(link));
    } else if (link != _link) {
      _nextLink = link;
    }
    return true;
  }

  void _use(SignInLink link) {
    _link = link;
    _linkError = null;
    _linkDead = false;
    _linkAsks = !ref.read(accountProvider.notifier).askedFor(link);
    if (!_linkAsks) unawaited(_signInWithLink(link));
  }

  Future<void> _signInWithLink(SignInLink link) async {
    // Called before the first build too, which has it.
    _linking = true;
    try {
      await ref.read(accountProvider.notifier).signInWithLink(link);
      if (mounted) return _done();
    } on Object catch (e) {
      if (!mounted) return;
      final account = ref.read(accountProvider.notifier);
      final dead = e is AccountError && e.code.startsWith('code_');
      if (dead) unawaited(account.useUpLink(link));
      if (_nextLink case final next?) {
        _nextLink = null;
        return setState(() => _use(next));
      }
      setState(() {
        _linking = false;
        _linkError = dead
            ? context.l10n.accountLinkDead
            : errorWords(e, context.l10n);
        _linkDead = dead;
        // Whoever is signed in only goes back to where they were.
        if (!dead || _isSignedIn) return;
        // Back to the code, or to where one is asked for.
        _link = null;
        if (_asked == null) _email.text = link.email;
      });
    }
  }

  bool get _isSignedIn {
    final session = ref.read(accountProvider).session;
    return session != null && !session.ended;
  }

  void _leaveLink(SignInLink link) {
    unawaited(ref.read(accountProvider.notifier).useUpLink(link));
    if (_isSignedIn && context.canPop()) return context.pop();
    setState(() {
      _link = null;
      _linkError = null;
    });
  }

  void _done() {
    final account = ref.read(accountProvider);
    final messenger = ScaffoldMessenger.of(context);
    final done = context.l10n.accountSignedInAs(
      ltr(account.session?.email ?? ''),
    );
    if (widget.onDone case final done?) {
      done();
    } else if (!context.canPop()) {
      context.go(accountPath);
    } else if (account.aside.isEmpty) {
      context.pop();
    } else {
      context.pushReplacement(addDataPath);
    }
    messenger.showSnackBar(SnackBar(content: Text(done)));
  }

  void _changeEmail() {
    unawaited(ref.read(accountProvider.notifier).forgetAskedCode());
    setState(() => _asked = null);
    _email.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _email.text.length,
    );
  }

  /// By the link: at once when this device asked for it, or else once the
  /// listener says so.
  Widget _linkPage(SignInLink link) {
    final words = context.l10n;
    final other = ref.watch(accountProvider).session?.email;
    return AccountScaffold(
      key: TestKeys.page('accountLink'),
      title: _linkAsks ? words.accountLinkQuestion : words.accountSignIn,
      children: [
        Text(ltr(link.email), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        if (!_linkDead && other != null && other != link.email) ...[
          Text(words.accountLinkSwitch),
          Text(ltr(other)),
          const SizedBox(height: 16),
        ],
        if (_linkError case final error?) ErrorNote(error),
        if (!_linkDead)
          BusyButton(
            label: words.accountSignIn,
            busyLabel: words.accountSigningIn,
            busy: _linking,
            onPressed: () {
              setState(() => _linkError = null);
              unawaited(_signInWithLink(link));
            },
          ),
        if (!_linking) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _leaveLink(link),
            child: Text(_linkDead ? words.close : words.cancel),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final theme = Theme.of(context);
    if (_link case final link?) return _linkPage(link);
    if (_asked case final asked?) {
      return AccountScaffold(
        key: TestKeys.page('accountCode'),
        title: words.accountCheckEmail,
        children: [
          if (_linkError case final error?) ErrorNote(error),
          CodeEntry(
            email: asked.email,
            sentAt: asked.at,
            onCode: _signIn,
            help: opensLinks ? words.accountCodeHelpLink : null,
            onSendAgain: () =>
                ref.read(accountProvider.notifier).sendCode(asked.email),
            onChangeEmail: _changeEmail,
          ),
        ],
      );
    }
    return AccountScaffold(
      key: TestKeys.page('accountSignIn'),
      title: words.accountSignIn,
      children: [
        if (_linkError case final error?) ErrorNote(error),
        Text(words.accountIntro(isolated(ref.watch(accountAppNameProvider)))),
        const SizedBox(height: 16),
        AutofillGroup(
          child: TextField(
            key: TestKeys.accountEmail,
            controller: _email,
            focusNode: _focus,
            autofocus: true,
            enabled: !_sending && !_opening,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.send,
            textDirection: TextDirection.ltr,
            autocorrect: false,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(
              labelText: words.accountEmail,
              error: switch (_error) {
                final error? => ErrorNote(error),
                null => null,
              },
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) {
              if (_error == null && _meant == null) return;
              setState(() => _error = _meant = null);
            },
            onSubmitted: (_) => unawaited(_send()),
          ),
        ),
        if (_meant case final meant?)
          Semantics(
            liveRegion: true,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () {
                  _email.text = meant;
                  setState(() => _meant = null);
                  focusAgain(_focus);
                },
                child: Text(words.accountDidYouMean(ltr(meant))),
              ),
            ),
          ),
        const SizedBox(height: 12),
        BusyButton(
          label: words.accountSendCode,
          busyLabel: words.accountSending,
          busy: _sending,
          onPressed: _opening ? null : () => unawaited(_send()),
        ),
        if (ref.watch(passkeysAvailableProvider).value ?? false) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: TestKeys.accountPasskey,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _opening || _sending
                ? null
                : () => unawaited(_usePasskey()),
            icon: const Icon(Icons.fingerprint),
            label: Text(words.accountUsePasskey, textAlign: TextAlign.center),
          ),
          if (_passkeyError case final error?) ErrorNote(error),
        ],
        const SizedBox(height: 24),
        Text(
          words.accountOptional,
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        ?ref.watch(accountPrivacyProvider),
      ],
    );
  }
}
