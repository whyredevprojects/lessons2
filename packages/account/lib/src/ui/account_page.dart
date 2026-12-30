import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show TestKeys, relativeTime;

import '../account_api.dart';
import '../account_notifier.dart';
import 'account_scaffold.dart';
import 'sign_in_page.dart';

/// The account: whether all is synced, where it is signed in, and the ways
/// out. Whoever isn't signed in gets the sign-in page here.
class AccountPage extends ConsumerStatefulWidget {
  const AccountPage({super.key});

  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends ConsumerState<AccountPage> {
  AccountDetails? _details;
  var _leaving = false;

  /// Whether this is the sign-in page, until that is done with it.
  late bool _signIn = ref.read(accountProvider).session == null;

  AccountNotifier get _account => ref.read(accountProvider.notifier);

  @override
  void initState() {
    super.initState();
    if (_signIn) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_account.sync());
      unawaited(_load());
    });
  }

  void _signedIn() {
    setState(() => _signIn = false);
    unawaited(_load());
    if (ref.read(accountProvider).aside.isNotEmpty) {
      unawaited(context.push(addDataPath));
    }
  }

  Future<void> _load() async {
    try {
      final details = await _account.details();
      if (mounted) setState(() => _details = details);
    } on AccountError {
      // The line about syncing says what is wrong.
    }
  }

  Future<bool> _confirm(
    String question,
    String detail,
    String action, {
    bool danger = false,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(question),
          content: Text(detail),
          actions: [
            TextButton(
              autofocus: true,
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.cancel),
            ),
            TextButton(
              style: danger
                  ? TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    )
                  : null,
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _change(Future<void> Function() change) async {
    final messenger = ScaffoldMessenger.of(context);
    final words = context.l10n;
    try {
      await change();
      await _load();
    } on AccountError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.words(words))));
    }
  }

  Future<void> _signOut() async {
    final words = context.l10n;
    final account = ref.read(accountProvider);
    final unsent =
        _account.hasUnsent ||
        (account.session?.ended ?? false) ||
        account.sync == SyncStatus.offline ||
        account.sync == SyncStatus.failed;
    final yes = await _confirm(
      words.accountSignOutQuestion,
      unsent ? words.accountSignOutUnsynced : words.accountSignOutDetail,
      words.accountSignOut,
    );
    if (!yes || !mounted) return;
    setState(() => _leaving = true);
    final router = GoRouter.of(context);
    await _account.signOut();
    leaveAccountPages(router);
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(accountProvider);
    final session = account.session;
    ref.listen(accountProvider, (_, now) {
      // Signed in on a page over this one.
      final under = !(ModalRoute.of(context)?.isCurrent ?? true);
      if (_signIn && under && now.session != null) {
        setState(() => _signIn = false);
        unawaited(_load());
      }
    });
    if (_signIn) return SignInPage(onDone: _signedIn);
    // Signed out just now, and leaving.
    if (session == null) return const Scaffold();
    final words = context.l10n;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final details = _details;
    Widget header(String text) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 4),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleMedium),
      ),
    );
    return AccountScaffold(
      key: TestKeys.page('account'),
      title: words.account,
      children: [
        SelectableText(ltr(session.email), style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(words.accountSameEverywhere, style: small),
        const SizedBox(height: 16),
        if (session.ended) ...[
          ErrorNote(words.accountSessionEnded),
          BusyButton(
            label: words.accountSignInAgain,
            onPressed: () async {
              await context.push(signInPath);
              if (mounted) await _load();
            },
          ),
        ] else
          Row(
            spacing: 8,
            children: [
              Expanded(child: _SyncLine(account)),
              TextButton(
                onPressed: account.sync == SyncStatus.syncing
                    ? null
                    : () => unawaited(_account.sync()),
                child: Text(words.accountSyncNow),
              ),
            ],
          ),
        const SizedBox(height: 8),
        Text(words.accountWhatSyncs, style: small),
        const SizedBox(height: 4),
        Text(words.accountWhatDoesnt, style: small),
        if (account.aside.isNotEmpty) ...[
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => context.push(addDataPath),
            child: Text(words.accountAddDeviceData),
          ),
        ],
        if (details != null && details.passkeys.isNotEmpty) ...[
          header(words.accountPasskeys),
          Text(words.accountPasskeysDetail, style: small),
          for (final passkey in details.passkeys)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(passkey.name ?? words.accountPasskeys),
              subtitle: switch (passkey.addedAt) {
                final at? => Text(
                  words.accountPasskeyAddedOn(
                    MaterialLocalizations.of(context).formatMediumDate(at),
                  ),
                ),
                null => null,
              },
              trailing: TextButton(
                onPressed: () async {
                  final yes = await _confirm(
                    words.accountPasskeyRemoveQuestion,
                    words.accountPasskeyRemoveDetail,
                    words.remove,
                    danger: true,
                  );
                  if (yes && mounted) {
                    await _change(() => _account.removePasskey(passkey.id));
                  }
                },
                child: Text(words.remove),
              ),
            ),
        ],
        if (details != null) ...[
          header(words.accountDevices),
          for (final device in details.devices)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(directed(device.client)),
              subtitle: device.current
                  ? Text(words.accountThisDevice)
                  : switch (device.lastUsed) {
                      final at? => Text(
                        words.accountLastUsed(relativeTime(words, at)),
                      ),
                      null => null,
                    },
              trailing: device.current
                  ? null
                  : TextButton(
                      onPressed: () async {
                        final yes = await _confirm(
                          words.accountDeviceSignOutQuestion(
                            isolated(device.client),
                          ),
                          words.accountDeviceSignOutDetail,
                          words.accountSignOut,
                        );
                        if (yes && mounted) {
                          await _change(
                            () => _account.signOutDevice(device.id),
                          );
                        }
                      },
                      child: Text(words.accountSignOut),
                    ),
            ),
        ],
        const SizedBox(height: 24),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: _leaving ? null : () => unawaited(_signOut()),
          child: Text(words.accountSignOut),
        ),
        const SizedBox(height: 8),
        // It takes a code, and the server takes one only from who is signed in.
        if (!session.ended)
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => context.push(deleteAccountPath),
            child: Text(words.accountDelete),
          ),
      ],
    );
  }
}

class _SyncLine extends StatelessWidget {
  const _SyncLine(this.account);

  final AccountState account;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final syncedAt = account.syncedAt;
    return Text(switch (account.sync) {
      SyncStatus.offline => words.accountSyncOffline,
      SyncStatus.failed => words.accountSyncFailed,
      SyncStatus.idle when syncedAt != null => words.accountSynced(
        relativeTime(words, syncedAt),
      ),
      _ => words.accountSyncing,
    });
  }
}
