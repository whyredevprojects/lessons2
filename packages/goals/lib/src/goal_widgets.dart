import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'goal.dart';
import 'goal_kind.dart';
import 'goal_providers.dart';
import 'mixed_goals.dart';

/// The kind of [goal], or null for one this app has no more.
GoalKind? kindOf(WidgetRef ref, Goal goal) =>
    kindOfId(ref.watch(goalKindsProvider), goal.kind);

/// How far a goal is: its bar, what is done and left of it, and what was
/// done lately.
class GoalProgress extends StatelessWidget {
  const GoalProgress({
    super.key,
    required this.kind,
    required this.goal,
    required this.status,
  });

  final GoalKind kind;
  final Goal goal;

  /// Null while it is worked out.
  final GoalStatus? status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final words = context.l10n;
    final status = this.status;
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final finishedAt = status?.finishedAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        // The line under it says the same in words.
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: status == null || status.total == 0
                ? 0
                : status.done / status.total,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        Text(
          [
            if (status == null)
              kind.count(words, goal.items.length)
            else
              kind.progress(words, status.done, status.total),
            ?status?.left,
            if (finishedAt != null)
              words.finishedOn(
                MaterialLocalizations.of(context).formatMediumDate(finishedAt),
              ),
          ].join(' · '),
          style: theme.textTheme.bodyMedium,
        ),
        if (status?.lately case final lately?) Text(lately, style: quiet),
      ],
    );
  }
}

/// What comes next in a goal, and the button that goes on with it. Nothing
/// once the goal is finished.
class GoalNextUp extends ConsumerWidget {
  const GoalNextUp({
    super.key,
    required this.kind,
    required this.goal,
    required this.status,
  });

  final GoalKind kind;
  final Goal goal;
  final GoalStatus? status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = this.status;
    final next = status?.next;
    if (status == null || next == null) return const SizedBox.shrink();
    final words = context.l10n;
    final theme = Theme.of(context);
    final current = kind.isCurrent(ref, next.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          words.nextInGoal(isolated(next.title)),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (next.hint case final hint?)
          Text(
            hint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            FilledButton.icon(
              onPressed: () => openGoalItem(context, ref, kind, goal, next.id),
              icon: Icon(current ? Icons.graphic_eq : kind.openIconOf(next.id)),
              label: Text(
                current
                    ? words.nowPlaying
                    : status.done == 0 && !next.started
                    ? words.startGoal
                    : words.resumeGoal,
              ),
            ),
            ?kind.secondAction(goal, status),
          ],
        ),
      ],
    );
  }
}

/// Goes on with [goal] at [itemId], and says so when that can't be opened.
Future<void> openGoalItem(
  BuildContext context,
  WidgetRef ref,
  GoalKind kind,
  Goal goal,
  String itemId,
) async {
  final goals = ref.read(goalsProvider.notifier);
  final messenger = ScaffoldMessenger.of(context);
  final gone = context.l10n.notAvailableAnyMore;
  if (await kind.open(context, ref, goal, itemId)) {
    await goals.use(goal.id);
  } else {
    messenger.showSnackBar(SnackBar(content: Text(gone)));
  }
}
