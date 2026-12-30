import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show TestKeys;

import '../account_api.dart';
import '../account_notifier.dart';
import 'account_scaffold.dart';

/// Asks whether what the device had of its own goes into the account. It may
/// be someone else's, so nothing of it is sent before the answer.
class AddDataPage extends ConsumerStatefulWidget {
  const AddDataPage({super.key});

  @override
  ConsumerState<AddDataPage> createState() => _AddDataPageState();
}

class _AddDataPageState extends ConsumerState<AddDataPage> {
  var _adding = false;
  String? _error;

  void _leave() => context.canPop() ? context.pop() : context.go(accountPath);

  Future<void> _add() async {
    setState(() {
      _adding = true;
      _error = null;
    });
    try {
      await ref.read(accountProvider.notifier).addAside();
      if (mounted) _leave();
    } on AccountError catch (e) {
      if (mounted) {
        setState(() {
          _adding = false;
          _error = e.words(context.l10n);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final aside = ref.watch(accountProvider.select((a) => a.aside));
    int count(List<String> kinds) =>
        kinds.fold(0, (n, kind) => n + (aside[kind] ?? 0));
    final goals = count(['goal']);
    final done = count(['done', 'chapter']);
    final favorites = count(['favorite']);
    final what = [
      if (goals > 0) words.accountCountGoals(goals),
      if (done > 0) words.accountCountDone(done),
      if (favorites > 0) words.accountCountFavorites(favorites),
      if (count(['place', 'recent']) > 0) words.accountCountListening,
    ];
    return AccountScaffold(
      key: TestKeys.page('accountAdd'),
      title: words.accountAddQuestion,
      onBack: _adding ? () {} : _leave,
      children: [
        if (what.isNotEmpty) Text(words.accountAddCounts(joinIsolated(what))),
        const SizedBox(height: 8),
        Text(words.accountAddDetail),
        if (_error case final error?) ErrorNote(error),
        const SizedBox(height: 24),
        BusyButton(label: words.accountAdd, busy: _adding, onPressed: _add),
        const SizedBox(height: 8),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: _adding ? null : _leave,
          child: Text(words.accountNotNow),
        ),
      ],
    );
  }
}
