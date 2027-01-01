import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show SliverMoreGroup, TestKeys;

import 'goal.dart';
import 'goal_providers.dart';
import 'goal_routes.dart';
import 'goal_widgets.dart';

/// The Goals tab: each goal, how far it is and a button to go on with it.
class GoalsPage extends ConsumerWidget {
  const GoalsPage({super.key});

  static const _maxWidth = 640.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kinds = {for (final k in ref.watch(goalKindsProvider)) k.id: k};
    final goals = [
      for (final goal in ref.watch(goalsProvider))
        if (kinds.containsKey(goal.kind)) goal,
    ];
    final open = <Goal>[];
    final finished = <Goal>[];
    for (final goal in goals) {
      final status = ref.watch(kinds[goal.kind]!.status(goal.id)).value;
      (status?.finished ?? false ? finished : open).add(goal);
    }
    Widget card(Goal goal) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _GoalCard(goal, key: ValueKey(goal.id)),
    );
    final note = ref.watch(goalsNoteProvider);
    return Material(
      key: TestKeys.page('goals'),
      color: Theme.of(context).colorScheme.surface,
      child: goals.isEmpty
          ? const _NoGoals()
          : LayoutBuilder(
              builder: (context, box) => CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: box.maxWidth > _maxWidth + 32
                          ? (box.maxWidth - _maxWidth) / 2
                          : 16,
                    ),
                    sliver: SliverMainAxisGroup(
                      slivers: [
                        SliverList.builder(
                          itemCount: open.length,
                          itemBuilder: (_, i) => card(open[i]),
                        ),
                        if (ref.watch(goalMakerProvider) case final maker?)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: OutlinedButton.icon(
                                onPressed: () => context.go(maker.location),
                                icon: Icon(maker.icon),
                                label: Text(maker.label(context.l10n)),
                              ),
                            ),
                          ),
                        if (finished.isNotEmpty)
                          SliverMoreGroup(
                            label: context.l10n.finishedGoals,
                            itemCount: finished.length,
                            initiallyExpanded: open.isEmpty,
                            itemsPadding: const EdgeInsets.only(top: 12),
                            itemBuilder: (_, i) => card(finished[i]),
                          ),
                        if (note != null)
                          SliverToBoxAdapter(
                            child: note(context, hasGoals: true),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _GoalCard extends ConsumerWidget {
  const _GoalCard(this.goal, {super.key});

  final Goal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kind = kindOf(ref, goal);
    if (kind == null) return const SizedBox.shrink();
    final status = ref.watch(kind.status(goal.id)).value;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(goalLocation(goal.id)),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      goal.name,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              GoalProgress(kind: kind, goal: goal, status: status),
              if (status?.next != null)
                GoalNextUp(kind: kind, goal: goal, status: status),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoGoals extends ConsumerWidget {
  const _NoGoals();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final words = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.flag_outlined,
                size: 48,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                words.noGoals,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                words.noGoalsDetail,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (ref.watch(goalMakerProvider) case final maker?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: FilledButton.icon(
                    onPressed: () => context.go(maker.location),
                    icon: Icon(maker.icon),
                    label: Text(maker.label(words)),
                  ),
                ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  for (final kind in ref.watch(goalKindsProvider))
                    FilledButton.tonalIcon(
                      onPressed: () => context.go(kind.browseLocation),
                      icon: Icon(kind.icon),
                      label: Text(kind.browse(words)),
                    ),
                ],
              ),
              ?ref.watch(goalsNoteProvider)?.call(context, hasGoals: false),
            ],
          ),
        ),
      ),
    );
  }
}
