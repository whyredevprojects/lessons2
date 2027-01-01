import 'package:app_core/app_core.dart' show completedLectureIdsProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:goals/goals.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';

import 'chapter_goals.dart';
import 'chapter_marks.dart';
import 'teacher_plans.dart';

/// Sets goals of chapters from the text's contents and from a chapter's end,
/// where a chapter in a goal is marked done.
class TextGoalsPlugin extends ReaderPlugin {
  const TextGoalsPlugin({required this.marks, this.classesOfChapter});

  final ChapterMarksStore marks;

  /// In place of opening each chapter to know its classes.
  final ClassesOfChapter Function(Ref ref)? classesOfChapter;

  @override
  String get id => 'goals';

  @override
  List<Override> get overrides => [
    chapterMarksStoreProvider.overrideWithValue(marks),
    if (classesOfChapter case final of?)
      classesOfChapterProvider.overrideWith(of),
  ];

  @override
  Widget chapterFoot(BuildContext context, ReaderScope scope) =>
      _ChapterFoot(scope.chapterKey);

  @override
  List<ChaptersAction> get contentsActions => const [_SetChaptersGoal()];
}

class _SetChaptersGoal extends ChaptersAction {
  const _SetChaptersGoal();

  @override
  IconData get icon => Icons.flag_outlined;

  @override
  String label(AppLocalizations words, {bool ofPart = false, bool on = false}) {
    if (on) return words.yourGoal;
    return ofPart ? words.setAsGoal : words.addToGoal;
  }

  static Goal? _goalOf(List<Goal> goals, String partId) => goals
      .where(
        (goal) =>
            goal
                .of(ChapterGoals.kindId)
                ?.sources
                .contains(ChapterGoals.sourceOf(partId)) ??
            false,
      )
      .firstOrNull;

  @override
  bool isOn(WidgetRef ref, String partId) =>
      ref.watch(goalsProvider.select((g) => _goalOf(g, partId) != null));

  @override
  Future<bool> run(
    BuildContext context,
    WidgetRef ref,
    ChapterPick chapters,
  ) async {
    final partId = chapters.partId;
    if (partId != null) {
      if (_goalOf(ref.read(goalsProvider), partId) case final goal?) {
        context.go(goalLocation(goal.id));
        return true;
      }
    }
    return showGoalSheet(
      context,
      kind: const ChapterGoals(),
      draft: Future.value((
        name: chapters.name,
        items: [
          for (final key in chapters.keys)
            GoalItem(key, followed: !chapters.single.contains(key)),
        ],
        groups: [
          for (final id in chapters.partIds)
            GoalGroup(
              ref.read(partNameProvider(id)) ?? chapters.name,
              source: ChapterGoals.sourceOf(id),
            ),
        ],
      )),
      sources: {for (final id in chapters.partIds) ChapterGoals.sourceOf(id)},
    );
  }
}

/// A chapter's end: for one in a goal, to mark it done and go on; for
/// another, a quiet way to set it as one. In a chapter of several goals, the
/// one gone on with last.
class _ChapterFoot extends ConsumerWidget {
  const _ChapterFoot(this.chapterKey);

  final String chapterKey;

  static const _kind = ChapterGoals();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref
        .watch(goalsProvider)
        .where((g) => g.of(ChapterGoals.kindId)?.has(chapterKey) ?? false)
        .firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: goal == null ? _setAsGoal(context, ref) : _of(context, ref, goal),
    );
  }

  Widget _setAsGoal(BuildContext context, WidgetRef ref) => Center(
    child: TextButton.icon(
      onPressed: () {
        final keys = ref.read(chapterKeysProvider).value ?? const <String>[];
        showGoalSheet(
          context,
          kind: _kind,
          draft: Future.value((
            name: ref.read(chapterNameProvider)(
              chapterKey,
              keys.indexOf(chapterKey),
            ),
            items: [GoalItem(chapterKey)],
            groups: const <GoalGroup>[],
          )),
        );
      },
      icon: const Icon(Icons.flag_outlined, size: 18),
      label: Text(context.l10n.setAsGoal),
    ),
  );

  Widget _of(BuildContext context, WidgetRef ref, Goal goal) {
    final words = context.l10n;
    final theme = Theme.of(context);
    final marks = ref.watch(chapterMarksProvider);
    if (!marks.containsKey(chapterKey)) {
      return Column(
        spacing: 8,
        children: [
          if (_heard(ref, goal))
            Text(words.heardOnChapter, textAlign: TextAlign.center),
          FilledButton.icon(
            onPressed: () async {
              final goals = ref.read(goalsProvider.notifier);
              await ref.read(chapterMarksProvider.notifier).mark([
                chapterKey,
              ], DateTime.now());
              await goals.use(goal.id);
            },
            icon: const Icon(Icons.check),
            label: Text(words.markChapterDone),
          ),
        ],
      );
    }
    // Of a mixed goal, the whole of it: a class may be what comes next.
    final kind = kindOf(ref, goal) ?? _kind;
    final here = goal.itemIdIn(ChapterGoals.kindId, chapterKey);
    final status = ref.watch(kind.status(goal.id)).value;
    // Worked out from before it was marked, for a moment.
    final done = goal.kind == ChapterGoals.kindId
        ? goal.items.where((i) => marks.containsKey(i.id)).length
        : {...?status?.doneAt.keys, here}.length;
    final finished = done == goal.items.length;
    final next = status?.next;
    return Column(
      spacing: 8,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            Icon(Icons.check_circle, color: theme.colorScheme.primary),
            Flexible(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  finished
                      ? words.goalFinished(isolated(goal.name))
                      : words.doneInGoal(
                          kind.progress(words, done, goal.items.length),
                          isolated(goal.name),
                        ),
                  style: finished ? theme.textTheme.titleMedium : null,
                ),
              ),
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            TextButton(
              onPressed: () =>
                  ref.read(chapterMarksProvider.notifier).unmark([chapterKey]),
              child: Text(words.undo),
            ),
            if (finished || next == null || next.id == here)
              FilledButton.tonal(
                onPressed: () => context.go(goalLocation(goal.id)),
                child: Text(words.seeGoal),
              )
            else
              FilledButton.tonal(
                onPressed: () =>
                    openGoalItem(context, ref, kind, goal, next.id),
                child: Text(words.nextInGoal(isolated(next.title))),
              ),
          ],
        ),
      ],
    );
  }

  /// Whether the goal's teacher's classes on the chapter were all heard.
  bool _heard(WidgetRef ref, Goal whole) {
    final goal = whole.of(ChapterGoals.kindId)!;
    if (goal.options[ChapterGoals.teacher] == null) return false;
    final plans = ref
        .watch(
          teacherPlansProvider(chapterSet([for (final i in goal.items) i.id])),
        )
        .value;
    final heard = ref.watch(completedLectureIdsProvider).value;
    final classes = plans == null
        ? null
        : ChapterGoals.planOf(goal, plans)?.classes[chapterKey];
    return classes != null &&
        heard != null &&
        classes.every((c) => heard.contains(c.id));
  }
}
