import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show TestKeys;

import '../account_api.dart';
import '../account_notifier.dart';
import 'account_scaffold.dart';
import 'code_entry.dart';

/// Deletes the account: what that means, a code by email (a device that is
/// signed in may be shared), and a last question.
class DeleteAccountPage extends ConsumerStatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  ConsumerState<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends ConsumerState<DeleteAccountPage> {
  var _keep = true;
  var _sending = false;
  var _deleting = false;
  DateTime? _sentAt;
  String? _error;
  late final _email = ref.read(accountProvider).session?.email ?? '';

  AccountNotifier get _account => ref.read(accountProvider.notifier);

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await _account.sendDeleteCode();
      if (mounted) setState(() => _sentAt = DateTime.now());
    } on AccountError catch (e) {
      if (mounted) setState(() => _error = e.words(context.l10n));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _delete(String code) async {
    final words = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(words.accountDeleteFinal),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context, false),
            child: Text(words.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(words.accountDelete),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _deleting = true);
    try {
      await _account.deleteAccount(code, keep: _keep);
    } on AccountError {
      if (mounted) setState(() => _deleting = false);
      rethrow;
    }
    // Off the account's page too, which would ask to sign in.
    leaveAccountPages(router);
    messenger.showSnackBar(SnackBar(content: Text(words.accountDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    if (_sentAt case final sentAt?) {
      return AccountScaffold(
        title: words.accountConfirmYou,
        onBack: _deleting ? () {} : null,
        children: [
          CodeEntry(
            email: _email,
            sentAt: sentAt,
            onCode: _delete,
            onSendAgain: _account.sendDeleteCode,
          ),
        ],
      );
    }
    return AccountScaffold(
      key: TestKeys.page('accountDelete'),
      title: words.accountDelete,
      children: [
        Text(words.accountDeleteDetail),
        const SizedBox(height: 8),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _keep,
          onChanged: _sending ? null : (on) => setState(() => _keep = on!),
          title: Text(words.accountDeleteKeep),
        ),
        if (_error case final error?) ErrorNote(error),
        const SizedBox(height: 16),
        BusyButton(
          label: words.accountDeleteSendCode,
          busyLabel: words.accountSending,
          busy: _sending,
          color: Theme.of(context).colorScheme.error,
          onPressed: () => unawaited(_send()),
        ),
      ],
    );
  }
}
