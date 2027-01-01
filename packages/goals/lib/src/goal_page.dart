import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show ListRow, SliverMoreGroup, TestKeys;

import 'goal.dart';
import 'goal_kind.dart';
import 'goal_providers.dart';
import 'goal_routes.dart';
import 'goal_widgets.dart';

/// One goal: how far it is, what is left of it, then what is done.
class GoalPage extends ConsumerWidget {
  const GoalPage({super.key, required this.goalId});

  final String goalId;

  static const _maxWidth = 720.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(goalProvider(goalId));
    final kind = goal == null ? null : kindOf(ref, goal);
    return Material(
      key: TestKeys.page('goal'),
      color: Theme.of(context).colorScheme.surface,
      child: goal == null || kind == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.l10n.goalGone),
                  TextButton(
                    onPressed: () => context.go(goalsLocation),
                    child: Text(context.l10n.goals),
                  ),
                ],
              ),
            )
          : _body(context, ref, goal, kind),
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, Goal goal, GoalKind kind) {
    final status = ref.watch(kind.status(goal.id)).value;
    bool isDone(int i) => status?.doneAt.containsKey(goal.items[i].id) ?? false;
    final todo = <_Part>[];
    final done = <_Part>[];
    for (final part in _partsOf(ref, goal, kind)) {
      (part.items.every(isDone) ? done : todo).add(part);
    }
    Widget row(_Part part) {
      _ItemRow item(int i) => _ItemRow(
        key: ValueKey(goal.items[i].id),
        goal: goal,
        kind: kind,
        index: i,
        done: isDone(i),
      );
      return switch (part.group) {
        null => item(part.items.single),
        final group => _GroupRow(
          key: ValueKey('group:${group.source ?? group.ids.join('|')}'),
          goal: goal,
          kind: kind,
          group: group,
          items: part.items,
          done: part.items.where(isDone).length,
          row: item,
        ),
      };
    }

    final settings = kind.settings(
      [for (final i in goal.items) i.id],
      goal.options,
      (options) => ref
          .read(goalsProvider.notifier)
          .save(goal.copyWith(options: options)),
    );
    return LayoutBuilder(
      builder: (context, box) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: box.maxWidth > _maxWidth
                  ? (box.maxWidth - _maxWidth) / 2
                  : 0,
            ),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            goal.name,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        _GoalMenu(goal),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        GoalProgress(kind: kind, goal: goal, status: status),
                        if (status?.next != null)
                          GoalNextUp(kind: kind, goal: goal, status: status),
                        ?settings,
                        if (goal.byAi)
                          Text(
                            context.l10n.goalAiChose,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (status != null) ...[
                  SliverList.builder(
                    itemCount: todo.length,
                    itemBuilder: (_, i) => ListRow(
                      last: i == todo.length - 1,
                      child: row(todo[i]),
                    ),
                  ),
                  if (done.isNotEmpty)
                    SliverMoreGroup(
                      label: context.l10n.doneWord,
                      itemCount: done.length,
                      initiallyExpanded: todo.isEmpty,
                      togglePadding: const EdgeInsets.symmetric(horizontal: 16),
                      itemBuilder: (_, i) => ListRow(
                        last: i == done.length - 1,
                        child: row(done[i]),
                      ),
                    ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A row of the page: one item, or a group with all of its items. By their
/// places in the goal.
typedef _Part = ({GoalGroup? group, List<int> items});

/// What [goal] is made of, each part where its first item is.
List<_Part> _partsOf(WidgetRef ref, Goal goal, GoalKind kind) {
  final groupOf = <String, GoalGroup>{};
  for (final group in goal.groups) {
    final ids = switch (group.source) {
      null => group.ids,
      final source => [
        // Until the page is read, its items are rows of their own.
        for (final i in ref.watch(kind.itemsOf(source)).value ?? const []) i.id,
      ],
    };
    for (final id in ids) {
      groupOf.putIfAbsent(id, () => group);
    }
  }
  final parts = <_Part>[];
  final places = <GoalGroup, _Part>{};
  for (final (i, item) in goal.items.indexed) {
    final group = groupOf[item.id];
    if (places[group] case final part?) {
      part.items.add(i);
      continue;
    }
    final part = (group: group, items: [i]);
    if (group != null) places[group] = part;
    parts.add(part);
  }
  return [
    for (final part in parts)
      // Of one class there is nothing to open.
      part.items.length > 1 ? part : (group: null, items: part.items),
  ];
}

/// Several items under one name, opened by a tap.
class _GroupRow extends ConsumerStatefulWidget {
  const _GroupRow({
    super.key,
    required this.goal,
    required this.kind,
    required this.group,
    required this.items,
    required this.done,
    required this.row,
  });

  final Goal goal;
  final GoalKind kind;
  final GoalGroup group;
  final List<int> items;

  /// How many of them are done.
  final int done;
  final Widget Function(int index) row;

  @override
  ConsumerState<_GroupRow> createState() => _GroupRowState();
}

class _GroupRowState extends ConsumerState<_GroupRow> {
  var _open = false;

  List<GoalItem> get _items => [
    for (final i in widget.items) widget.goal.items[i],
  ];

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final _GroupRow(:goal, :kind, :group, :items, :done) = widget;
    final seconds = _items.fold(0, (n, i) => n + i.seconds);
    final all = done == items.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: _open,
          child: ListTile(
            contentPadding: const EdgeInsetsDirectional.only(start: 4, end: 4),
            leading: Checkbox(
              tristate: true,
              value: all ? true : (done == 0 ? false : null),
              semanticLabel: words.markDone,
              onChanged: (_) => all
                  ? kind.setDone(ref.read, _items, done: false)
                  : _setDone(context, kind, _items),
            ),
            title: Text(
              group.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              [
                kind.progress(words, done, items.length),
                if (seconds > 0) goalLength(words, seconds),
              ].join(' · '),
            ),
            onTap: () => setState(() => _open = !_open),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_open ? Icons.expand_less : Icons.expand_more),
                PopupMenuButton<VoidCallback>(
                  tooltip: words.moreActions,
                  onSelected: (run) => run(),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: () => ref
                          .read(goalsProvider.notifier)
                          .save(
                            goal.removingGroup(group, {
                              for (final i in _items) i.id,
                            }),
                          ),
                      child: Text(words.removeFromGoal),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (_open)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 24),
            child: Column(
              children: [
                for (final i in items)
                  ListRow(last: i == items.last, child: widget.row(i)),
              ],
            ),
          ),
      ],
    );
  }
}

class _ItemRow extends ConsumerWidget {
  const _ItemRow({
    super.key,
    required this.goal,
    required this.kind,
    required this.index,
    required this.done,
  });

  final Goal goal;
  final GoalKind kind;
  final int index;
  final bool done;

  GoalItem get item => goal.items[index];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.l10n;
    final about = ref.watch(kind.words(item));
    final current = kind.isCurrent(ref, item.id);
    final gone = about.hasError;
    final title = gone ? words.notAvailableAnyMore : about.value?.title ?? '';
    final subtitle = about.value?.subtitle;
    return ListTile(
      selected: current,
      contentPadding: const EdgeInsetsDirectional.only(start: 4, end: 4),
      leading: Checkbox(
        value: done,
        semanticLabel: words.markDone,
        onChanged: (_) => _mark(context, ref),
      ),
      title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: subtitle == null ? null : Text(subtitle),
      enabled: !gone,
      onTap: () => openGoalItem(context, ref, kind, goal, item.id),
      trailing: PopupMenuButton<VoidCallback>(
        tooltip: words.moreActions,
        onSelected: (run) => run(),
        itemBuilder: (_) => [
          if (!done && index > 0)
            PopupMenuItem(
              value: () => _markTo(context),
              child: Text(words.doneUpToHere),
            ),
          PopupMenuItem(
            value: () =>
                ref.read(goalsProvider.notifier).save(goal.removing(item.id)),
            child: Text(words.removeFromGoal),
          ),
        ],
      ),
    );
  }

  Future<void> _mark(BuildContext context, WidgetRef ref) => done
      ? kind.setDone(ref.read, [item], done: false)
      : _setDone(context, kind, [item]);

  /// Marks those up to this one that aren't done yet; the others keep when
  /// they were.
  Future<void> _markTo(BuildContext context) =>
      _setDone(context, kind, goal.items.sublist(0, index + 1), longAgo: true);
}

/// The rows go to the other list, perhaps out of sight: undone from here.
Future<void> _setDone(
  BuildContext context,
  GoalKind kind,
  List<GoalItem> items, {
  bool longAgo = false,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final words = context.l10n;
  // The row, and its ref, are gone once it is marked.
  final container = ProviderScope.containerOf(context, listen: false);
  final before = await kind.doneOf(container.read, [
    for (final i in items) i.id,
  ]);
  final marked = [
    for (final i in items)
      if (!before.contains(i.id)) i,
  ];
  await kind.setDone(container.read, marked, done: true, longAgo: longAgo);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(words.doneWord),
        persist: false,
        action: SnackBarAction(
          label: words.undo,
          onPressed: () => kind.setDone(container.read, marked, done: false),
        ),
      ),
    );
}

class _GoalMenu extends ConsumerWidget {
  const _GoalMenu(this.goal);

  final Goal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.l10n;
    return PopupMenuButton<VoidCallback>(
      tooltip: words.moreActions,
      onSelected: (run) => run(),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: () => _rename(context, ref),
          child: Text(words.renameGoal),
        ),
        PopupMenuItem(
          value: () => _delete(context, ref),
          child: Text(words.deleteGoal),
        ),
      ],
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(goal.name),
    );
    if (name != null && name.isNotEmpty) {
      await ref.read(goalsProvider.notifier).save(goal.copyWith(name: name));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final router = GoRouter.of(context);
    final goals = ref.read(goalsProvider.notifier);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.deleteGoalQuestion),
        content: Text(context.l10n.deleteGoalDetail),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (sure != true) return;
    router.go(goalsLocation);
    await goals.remove(goal.id);
  }
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog(this.name);

  final String name;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_name.text.trim());

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.renameGoal),
    content: TextField(
      controller: _name,
      autofocus: true,
      decoration: InputDecoration(labelText: context.l10n.goalName),
      onSubmitted: (_) => _save(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(onPressed: _save, child: Text(context.l10n.save)),
    ],
  );
}
