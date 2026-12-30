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

/// Adds a passkey: what it is, and for a sign-in of longer ago a code by email
/// first, since the phone may be in someone else's hands.
class AddPasskeyPage extends ConsumerStatefulWidget {
  const AddPasskeyPage({super.key});

  @override
  ConsumerState<AddPasskeyPage> createState() => _AddPasskeyPageState();
}

class _AddPasskeyPageState extends ConsumerState<AddPasskeyPage> {
  var _adding = false;
  String? _error;

  /// When the code being waited for was sent.
  DateTime? _sentAt;

  AccountNotifier get _account => ref.read(accountProvider.notifier);

  Future<void> _add() async {
    if (_adding) return;
    final words = context.l10n;
    setState(() {
      _adding = true;
      _error = null;
    });
    try {
      if (await _account.addPasskey() && mounted) {
        final messenger = ScaffoldMessenger.of(context);
        context.canPop() ? context.pop() : context.go(accountPath);
        messenger.showSnackBar(
          SnackBar(content: Text(words.accountPasskeyAdded)),
        );
        return;
      }
    } on AccountError catch (e) {
      if (e.code == 'not_fresh') {
        await _askWho();
      } else if (mounted) {
        setState(() => _error = e.words(words));
      }
    } on Object {
      if (mounted) setState(() => _error = words.accountPasskeyFailed);
    }
    if (mounted) setState(() => _adding = false);
  }

  Future<void> _askWho() async {
    try {
      await _account.sendConfirmCode();
      if (mounted) setState(() => _sentAt = DateTime.now());
    } on Object catch (e) {
      if (mounted) setState(() => _error = errorWords(e, context.l10n));
    }
  }

  Future<void> _confirm(String code) async {
    await _account.confirm(code);
    if (!mounted) return;
    setState(() => _sentAt = null);
    unawaited(_add());
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    if (_sentAt case final sentAt?) {
      return AccountScaffold(
        title: words.accountCheckEmail,
        children: [
          CodeEntry(
            email: ref.read(accountProvider).session?.email ?? '',
            sentAt: sentAt,
            onCode: _confirm,
            onSendAgain: _account.sendConfirmCode,
          ),
        ],
      );
    }
    return AccountScaffold(
      key: TestKeys.page('accountPasskey'),
      title: words.accountPasskeyAdd,
      children: [
        Text(words.accountPasskeyExplain),
        const SizedBox(height: 12),
        Text(words.accountPasskeyShared),
        if (_error case final error?) ErrorNote(error),
        const SizedBox(height: 24),
        BusyButton(
          label: words.accountContinue,
          busy: _adding,
          onPressed: () => unawaited(_add()),
        ),
      ],
    );
  }
}
