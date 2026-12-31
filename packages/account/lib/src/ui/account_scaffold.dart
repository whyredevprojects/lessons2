import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../account_api.dart';

const accountPath = '/account';
const signInPath = '$accountPath/sign-in';
const addDataPath = '$accountPath/add';
const addPasskeyPath = '$accountPath/passkey';
const deleteAccountPath = '$accountPath/delete';

/// Opens the sign-in page, for what needs one; it comes back here after.
Future<void> openSignIn(BuildContext context) => context.push(signInPath);

/// Leaves the account's pages for what is under them; for the app's first when
/// there is nothing.
void leaveAccountPages(GoRouter router) {
  final first = router.routerDelegate.currentConfiguration.matches.firstOrNull;
  if (first?.matchedLocation.startsWith(accountPath) ?? true) {
    // Popping down to the account's own page would leave that one empty.
    return router.go('/');
  }
  bool here() => router.state.uri.path.startsWith(accountPath);
  while (here() && router.canPop()) {
    router.pop();
  }
  if (here()) router.go('/');
}

/// Goes back to a field that was just submitted, or was off meanwhile. Not at
/// once: one left and come back to right away shows a cursor but, in a
/// browser, gets no keyboard.
void focusAgain(FocusNode field) {
  field.unfocus();
  Timer(const Duration(milliseconds: 100), () {
    if (field.context?.mounted ?? false) field.requestFocus();
  });
}

/// One narrow column that scrolls, for a small screen with its keyboard open.
class AccountScaffold extends StatefulWidget {
  const AccountScaffold({
    super.key,
    required this.title,
    required this.children,
    this.onBack,
  });

  final String title;
  final List<Widget> children;

  /// In place of leaving the page.
  final VoidCallback? onBack;

  @override
  State<AccountScaffold> createState() => _AccountScaffoldState();
}

class _AccountScaffoldState extends State<AccountScaffold> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: widget.onBack == null,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) widget.onBack?.call();
    },
    child: Scaffold(
      appBar: AppBar(
        // Going back to the top with the Tab key shows the top.
        leading: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (focused) {
            if (focused && _scroll.hasClients) _scroll.jumpTo(0);
          },
          child: widget.onBack == null && !context.canPop()
              ? IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: context.l10n.close,
                  onPressed: () => context.go('/'),
                )
              : BackButton(onPressed: widget.onBack ?? () => context.pop()),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      widget.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...widget.children,
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// What went wrong, in words, read out once.
class ErrorNote extends StatelessWidget {
  const ErrorNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Icon(Icons.error_outline, size: 20, color: color),
            Expanded(
              child: Text(text, style: TextStyle(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}

/// A page's main button: it says what it is doing while it does it.
class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.busyLabel,
    this.color,
  });

  final String label;
  final String? busyLabel;
  final bool busy;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      backgroundColor: color,
      foregroundColor: color == null
          ? null
          : Theme.of(context).colorScheme.onError,
    ),
    onPressed: busy ? null : onPressed,
    child: busy
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              Flexible(
                child: Semantics(
                  liveRegion: true,
                  child: Text(busyLabel ?? label),
                ),
              ),
            ],
          )
        : Text(label, textAlign: TextAlign.center),
  );
}

/// What to say of anything that went wrong.
String errorWords(Object error, AppLocalizations words) =>
    error is AccountError ? error.words(words) : words.accountError;

extension AccountErrorWords on AccountError {
  String words(AppLocalizations words) => switch (code) {
    AccountError.offline => words.accountOffline,
    'invalid_email' => words.accountEmailInvalid,
    'rate_limited' => words.accountWaitMinutes(
      ((retryAfter ?? const Duration(minutes: 1)).inSeconds / 60).ceil(),
    ),
    'email_failed' => words.accountSendFailed,
    'code_wrong' => words.accountCodeWrong(triesLeft ?? 1),
    'code_locked' => words.accountCodeLocked,
    'code_expired' => words.accountCodeExpired,
    'passkey_none' || 'passkey_unknown' => words.accountPasskeyNone,
    'passkey_exists' => words.accountPasskeyExists,
    'passkey_failed' || 'passkey_expired' => words.accountPasskeyFailed,
    AccountError.signedOut => words.accountSessionEnded,
    _ => words.accountError,
  };
}
