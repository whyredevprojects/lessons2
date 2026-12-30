import 'dart:async';

import 'package:app_shell/app_shell.dart' show AppMenu;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show TestKeys;

import '../account_notifier.dart';
import 'account_scaffold.dart';

/// The menu's row, for `LibraryConfig.menuItems`: signing in, or the account.
class AccountMenuItem extends StatelessWidget {
  const AccountMenuItem({super.key});

  @override
  Widget build(BuildContext context) => _AccountRow(
    key: TestKeys.menuAccount,
    onTap: () {
      AppMenu.close(context);
      unawaited(context.push(accountPath));
    },
  );
}

/// The same row, for `LibraryConfig.settingsItems`.
class AccountSettingsItem extends StatelessWidget {
  const AccountSettingsItem({super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Divider(),
      _AccountRow(
        key: TestKeys.settingsAccount,
        onTap: () => unawaited(context.push(accountPath)),
      ),
    ],
  );
}

class _AccountRow extends ConsumerWidget {
  const _AccountRow({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.l10n;
    final session = ref.watch(accountProvider.select((a) => a.session));
    return ListTile(
      leading: const Icon(Icons.account_circle_outlined),
      title: Text(session == null ? words.accountSignIn : words.account),
      subtitle: Text(
        session == null
            ? words.accountSignInDetail
            : session.ended
            ? words.accountSignInAgain
            : ltr(session.email),
      ),
      onTap: onTap,
    );
  }
}

/// What the Goals tab says of signing in, for `goalsOverrides`' note: goals
/// are what someone would be sorry to lose. Nothing once they are signed in,
/// or dismissed it.
Widget accountGoalsNote(BuildContext context, {required bool hasGoals}) =>
    _GoalsNote(hasGoals: hasGoals);

class _GoalsNote extends ConsumerWidget {
  const _GoalsNote({required this.hasGoals});

  final bool hasGoals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider);
    if (account.session != null) return const SizedBox.shrink();
    final words = context.l10n;
    final theme = Theme.of(context);
    void signIn() => unawaited(context.push(signInPath));
    if (!hasGoals) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: TextButton(
          onPressed: signIn,
          child: Text(words.accountHaveGoals, textAlign: TextAlign.center),
        ),
      );
    }
    if (account.goalsNoteOff) return const SizedBox.shrink();
    return Row(
      children: [
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: [
              Text(
                words.accountGoalsLine,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              TextButton(onPressed: signIn, child: Text(words.accountSignIn)),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close, size: 18),
          tooltip: words.accountGoalsLineDismiss,
          onPressed: () =>
              unawaited(ref.read(accountProvider.notifier).turnGoalsNoteOff()),
        ),
      ],
    );
  }
}
