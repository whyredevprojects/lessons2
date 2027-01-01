import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'goal.dart';
import 'goal_kind.dart';
import 'goal_providers.dart';
import 'goal_routes.dart';
import 'goal_widgets.dart' show kindOf;

/// What a goal would be made of, before it is set: each item once. `groups`
/// are the sections among them, each by its source.
typedef GoalDraft = ({
  String name,
  List<GoalItem> items,
  List<GoalGroup> groups,
});

/// Shows what a goal of [draft] would be, to name it and set it, or to add
/// it to a goal there is. True when either was done.
Future<bool> showGoalSheet(
  BuildContext context, {
  required GoalKind kind,
  required Future<GoalDraft> draft,
  Set<String> sources = const {},
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  final words = context.l10n;
  final result = await showModalBottomSheet<({String goalId, String said})>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _GoalSheet(kind: kind, draft: draft, sources: sources),
  );
  if (result == null) return false;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(result.said),
        // With an action it would stay up until it is dismissed.
        persist: false,
        action: SnackBarAction(
          label: words.view,
          onPressed: () => router.go(goalLocation(result.goalId)),
        ),
      ),
    );
  return true;
}

class _GoalSheet extends ConsumerStatefulWidget {
  const _GoalSheet({
    required this.kind,
    required this.draft,
    required this.sources,
  });

  final GoalKind kind;
  final Future<GoalDraft> draft;
  final Set<String> sources;

  @override
  ConsumerState<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends ConsumerState<_GoalSheet> {
  final _name = TextEditingController();
  var _options = const <String, String>{};
  GoalDraft? _draft;
  var _done = 0;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final draft = await widget.draft;
      if (!mounted) return;
      final done = await widget.kind.doneOf(ref.read, {
        for (final i in draft.items) i.id,
      });
      if (!mounted) return;
      _name.text = draft.name;
      setState(() {
        _draft = draft;
        _done = done.length;
      });
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _close(String goalId, String said) =>
      Navigator.of(context).pop((goalId: goalId, said: said));

  Future<void> _set(GoalDraft draft) async {
    final name = _name.text.trim();
    final said = context.l10n.goalSet;
    final goal = await ref
        .read(goalsProvider.notifier)
        .add(
          name: name.isEmpty ? draft.name : name,
          kind: widget.kind.id,
          items: draft.items,
          options: _options,
          sources: widget.sources,
          // All of one section is the goal itself, not a part of it.
          groups: draft.groups.length > 1 || draft.items.any((i) => !i.followed)
              ? draft.groups
              : const [],
        );
    if (mounted) _close(goal.id, said);
  }

  Future<void> _addTo(Goal goal, GoalDraft draft) async {
    final kind = widget.kind.id;
    // Of another kind by now: it takes both.
    final into = goal.kind == kind ? goal : goal.mixed();
    String named(String id) => into.itemIdIn(kind, id);
    final had = into.groups;
    final longer = into
        .adding(
          [
            for (final i in draft.items)
              GoalItem(named(i.id), seconds: i.seconds, followed: i.followed),
          ],
          sources: {for (final s in widget.sources) named(s)},
        )
        .grouped([
          // Until now the goal was one section, which needed no name beside
          // it.
          if (had.isEmpty &&
              draft.groups.isNotEmpty &&
              into.sources.length == 1)
            GoalGroup(goal.name, source: into.sources.single),
          ...had,
          for (final g in draft.groups)
            if (!into.sources.contains(named(g.source!)))
              GoalGroup(g.name, source: named(g.source!)),
        ]);
    final said = longer.items.length == goal.items.length
        ? context.l10n.alreadyInGoal(isolated(goal.name))
        : context.l10n.addedToGoal(isolated(goal.name));
    await ref.read(goalsProvider.notifier).save(longer);
    if (mounted) _close(goal.id, said);
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final theme = Theme.of(context);
    final kind = widget.kind;
    final draft = _draft;
    if (draft == null || draft.items.isEmpty) {
      return SizedBox(
        height: 160,
        width: double.infinity,
        child: Center(
          child: _error != null || draft != null
              ? Text(words.nothingForGoal)
              : const CircularProgressIndicator(),
        ),
      );
    }
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final seconds = draft.items.fold(0, (n, i) => n + i.seconds);
    final others = [
      for (final goal in ref.watch(goalsProvider))
        if (kindOf(ref, goal) != null) goal,
    ];
    final settings = kind.settings(
      [for (final i in draft.items) i.id],
      _options,
      (options) => setState(() => _options = options),
    );
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(words.setAGoal, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            [
              kind.count(words, draft.items.length),
              if (seconds > 0) goalLength(words, seconds),
            ].join(' · '),
            style: quiet,
          ),
          if (_done > 0) Text(kind.doneAlready(words, _done), style: quiet),
          if (draft.items.length > kind.big) Text(words.bigGoal, style: quiet),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: InputDecoration(
              labelText: words.goalName,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _set(draft),
          ),
          if (settings != null) ...[const SizedBox(height: 12), settings],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _set(draft),
            icon: const Icon(Icons.flag),
            label: Text(words.setGoal),
          ),
          if (others.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(words.orAddToGoal, style: theme.textTheme.titleSmall),
            for (final goal in others)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.add),
                title: Text(goal.name),
                subtitle: Text(
                  kindOf(ref, goal)!.count(words, goal.items.length),
                ),
                onTap: () => _addTo(goal, draft),
              ),
          ],
        ],
      ),
    );
  }
}
