import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:go_router/go_router.dart';
import 'package:goals/goals.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart' show durationOfSeconds;

import 'chapter_marks.dart';
import 'teacher_plans.dart';

/// Goals of chapters, done as the reader marks them, read with or without a
/// teacher's classes.
class ChapterGoals extends GoalKind {
  const ChapterGoals();

  static const kindId = 'chapters';

  /// The goal's option that has its teacher ([TeacherPlan.choice]).
  static const teacher = 'teacher';

  @override
  String get id => kindId;

  @override
  IconData get icon => Icons.menu_book_outlined;

  @override
  IconData get openIcon => Icons.menu_book;

  @override
  String get browseLocation => TextRoutes.home;

  @override
  int get big => 100;

  @override
  String count(AppLocalizations words, int items) => words.chapterCount(items);

  @override
  String progress(AppLocalizations words, int done, int total) =>
      words.chaptersDone(done, total);

  @override
  String doneAlready(AppLocalizations words, int done) =>
      words.chaptersDoneAlready(done);

  @override
  String browse(AppLocalizations words) => words.browseText;

  @override
  ProviderListenable<AsyncValue<GoalStatus>> status(String goalId) =>
      chapterGoalStatusProvider(goalId);

  @override
  ProviderListenable<AsyncValue<List<GoalItem>>> itemsOf(String source) =>
      _chaptersOf(source);

  /// What a part of the text is called among a goal's sources.
  static String sourceOf(String partId) => '$_part$partId';
  static const _part = 'part:';

  @override
  Future<Set<String>> doneOf(Read read, Iterable<String> ids) async {
    final marks = read(chapterMarksProvider);
    return {...ids.where(marks.containsKey)};
  }

  @override
  Future<void> setDone(
    Read read,
    List<GoalItem> items, {
    required bool done,
    bool longAgo = false,
  }) {
    final marks = read(chapterMarksProvider.notifier);
    final keys = [for (final i in items) i.id];
    return done
        ? marks.mark(keys, longAgo ? GoalStatus.longAgo : DateTime.now())
        : marks.unmark(keys);
  }

  /// Opens the chapter where the reader left off in it, with the goal's
  /// teacher as the reader's. Plays nothing.
  @override
  Future<bool> open(
    BuildContext context,
    WidgetRef ref,
    Goal goal,
    String itemId,
  ) async {
    final router = GoRouter.of(context);
    final settings = ref.read(textSettingsProvider.notifier);
    final line = ref
        .read(recentlyReadProvider)
        .where((r) => r.place.chapterKey == itemId)
        .firstOrNull
        ?.place
        .lineId;
    final classes = await _planOf(ref.read, goal);
    if (classes?.classes[itemId]?.firstOrNull case final first?) {
      await settings.setPreferredSeries(first.seriesId, teacher: first.teacher);
    }
    router.go(TextRoutes.chapter(itemId, lineId: line));
    return true;
  }

  static Future<TeacherPlan?> _planOf(Read read, Goal goal) async {
    if (goal.options[teacher] == null) return null;
    final plans = await read(
      teacherPlansProvider(chapterSet([for (final i in goal.items) i.id]))
          .future,
    );
    return planOf(goal, plans);
  }

  /// The plan of [goal]'s teacher; null for no teacher.
  static TeacherPlan? planOf(Goal goal, List<TeacherPlan> plans) {
    final choice = goal.options[teacher];
    return choice == null
        ? null
        : plans.where((p) => p.choice == choice).firstOrNull;
  }

  @override
  ProviderListenable<AsyncValue<ItemWords>> words(GoalItem item) =>
      _chapterWords(item.id);

  @override
  Widget settings(
    List<String> itemIds,
    Map<String, String> options,
    ValueChanged<Map<String, String>> onChanged,
  ) => _TeacherChoice(itemIds, options, onChanged);

  @override
  Widget? secondAction(Goal goal, GoalStatus status) => switch (status.next) {
    final next? when goal.options[teacher] != null => _ListenButton(
      goal,
      next.id,
    ),
    _ => null,
  };
}

final _chaptersOf = FutureProvider.autoDispose.family<List<GoalItem>, String>(
  (ref, source) async => [
    for (final key in await ref.watch(
      partChaptersProvider(source.substring(ChapterGoals._part.length)).future,
    ))
      GoalItem(key),
  ],
);

final _chapterWords = FutureProvider.autoDispose.family<ItemWords, String>((
  ref,
  key,
) async {
  final name = ref.watch(chapterNameProvider);
  final keys = await ref.watch(chapterKeysProvider.future);
  final at = keys.indexOf(key);
  if (at < 0) throw StateError('No chapter "$key"');
  return (title: name(key, at), subtitle: null);
});

final chapterGoalStatusProvider = FutureProvider.autoDispose
    .family<GoalStatus, String>((ref, goalId) async {
      final goal = ref.watch(goalProvider(goalId));
      if (goal == null) return const GoalStatus(total: 0, doneAt: {});
      final words = ref.watch(interfaceWordsProvider);
      final marks = ref.watch(chapterMarksProvider);
      final keys = await ref.watch(chapterKeysProvider.future);
      final doneAt = {
        for (final i in goal.items)
          if (marks[i.id] case final at?) i.id: at,
      };

      final next = goal.nextAfterLast({
        ...doneAt,
        // One that the text no longer has can't be gone on with.
        for (final i in goal.items)
          if (!keys.contains(i.id)) i.id: GoalStatus.longAgo,
      })?.id;

      String? left;
      if (goal.options[ChapterGoals.teacher] != null) {
        final plans = await ref.watch(
          teacherPlansProvider(chapterSet([for (final i in goal.items) i.id]))
              .future,
        );
        final heard = await ref.watch(completedLectureIdsProvider.future);
        final plan = ChapterGoals.planOf(goal, plans);
        // A class on two chapters is heard once.
        final classes = <String, int>{};
        var on = 0;
        for (final i in goal.items) {
          final here = plan?.classes[i.id];
          if (here == null || doneAt.containsKey(i.id)) continue;
          on++;
          for (final c in here) {
            if (!heard.contains(c.id)) classes[c.id] = c.seconds;
          }
        }
        final seconds = classes.values.fold(0, (a, b) => a + b);
        final chapters = goal.items.length - doneAt.length;
        if (seconds >= 60) {
          final time = goalLength(words, seconds);
          left = on == chapters
              ? words.classesLeft(time)
              : words.classesLeftOn(time, on, chapters);
        }
      }

      final since = GoalStatus.since();
      final lately = doneAt.values.where((at) => at.isAfter(since)).length;
      final begun = ref.watch(
        recentlyReadProvider.select(
          (read) => read.any((r) => r.place.chapterKey == next),
        ),
      );
      return GoalStatus(
        total: goal.items.length,
        doneAt: doneAt,
        next: next == null
            ? null
            : GoalNext(
                next,
                ref.watch(chapterNameProvider)(next, keys.indexOf(next)),
                started: begun,
              ),
        left: left,
        lately: lately == 0 ? null : words.chaptersLately(lately),
      );
    });

/// Plays the goal's teacher's next class on a chapter, and opens the chapter
/// to follow it. Nothing when they have none left there.
class _ListenButton extends ConsumerWidget {
  const _ListenButton(this.goal, this.chapterKey);

  final Goal goal;
  final String chapterKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref
        .watch(
          teacherPlansProvider(chapterSet([for (final i in goal.items) i.id])),
        )
        .value;
    final heard = ref.watch(completedLectureIdsProvider).value;
    if (plans == null || heard == null) return const SizedBox.shrink();
    final next = ChapterGoals.planOf(
      goal,
      plans,
    )?.classes[chapterKey]?.where((c) => !heard.contains(c.id)).firstOrNull;
    if (next == null) return const SizedBox.shrink();
    return OutlinedButton.icon(
      onPressed: () => _listen(context, ref, next),
      icon: const Icon(Icons.headphones_outlined),
      label: Text(context.l10n.listen),
    );
  }

  Future<void> _listen(
    BuildContext context,
    WidgetRef ref,
    ChapterClass next,
  ) async {
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final unavailable = context.l10n.classUnavailable;
    final goals = ref.read(goalsProvider.notifier);
    final playback = ref.read(textPlaybackProvider);
    final alignments = ref.read(chapterAlignmentsProvider(chapterKey).future);
    // Where the class comes to the chapter: it may read others before it.
    Future<Duration> start() async {
      final here = (await alignments)?.lectures
          .where((l) => l.id == next.id)
          .firstOrNull;
      return durationOfSeconds(here?.chapterStartSeconds ?? 0);
    }

    final saved = await ref
        .read(userStateDataSourceProvider)
        .getPlaybackPosition(next.id);
    final ok = await playback.playLecture(
      chapterKey,
      next.id,
      saved?.position ?? await start(),
    );
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(unavailable)));
      return;
    }
    await goals.use(goal.id);
    router.go(TextRoutes.chapter(chapterKey));
  }
}

/// Whose classes to go through the chapters with, of those who have any.
class _TeacherChoice extends ConsumerWidget {
  const _TeacherChoice(this.keys, this.options, this.onChanged);

  final List<String> keys;
  final Map<String, String> options;
  final ValueChanged<Map<String, String>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(teacherPlansProvider(chapterSet(keys))).value;
    if (plans == null || plans.isEmpty) return const SizedBox.shrink();
    final words = context.l10n;
    final quiet = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final chosen = options[ChapterGoals.teacher];
    return DropdownButtonFormField<String?>(
      initialValue: plans.any((p) => p.choice == chosen) ? chosen : null,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: ref.watch(seriesWordingProvider).name,
        border: const OutlineInputBorder(),
      ),
      itemHeight: null,
      selectedItemBuilder: (_) => [
        Text(words.noPreference),
        for (final p in plans) Text(p.name, overflow: TextOverflow.ellipsis),
      ],
      items: [
        DropdownMenuItem(child: Text(words.noPreference)),
        for (final p in plans)
          DropdownMenuItem(
            value: p.choice,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(p.name, overflow: TextOverflow.ellipsis),
                  if (!p.apart)
                    Text(
                      words.onChapters(p.classes.length, keys.length),
                      style: quiet,
                    ),
                ],
              ),
            ),
          ),
      ],
      onChanged: (choice) => onChanged({
        for (final MapEntry(:key, :value) in options.entries)
          if (key != ChapterGoals.teacher) key: value,
        ChapterGoals.teacher: ?choice,
      }),
    );
  }
}
