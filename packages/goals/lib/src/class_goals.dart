import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show formatLength;

import 'goal.dart';
import 'goal_kind.dart';
import 'goal_providers.dart';

/// Goals of classes, done as they are heard to their ends (or marked): the
/// same completions the class pages show.
class ClassGoals extends GoalKind {
  const ClassGoals({this.browseLocation = LibraryPaths.home});

  static const kindId = 'classes';

  @override
  String get id => kindId;

  @override
  IconData get icon => Icons.headphones_outlined;

  @override
  IconData get openIcon => Icons.play_arrow;

  @override
  final String browseLocation;

  @override
  int get big => 200;

  @override
  String count(AppLocalizations words, int items) => words.classCount(items);

  @override
  String progress(AppLocalizations words, int done, int total) =>
      words.classesDone(done, total);

  @override
  String doneAlready(AppLocalizations words, int done) =>
      words.classesDoneAlready(done);

  @override
  String browse(AppLocalizations words) => words.browseClasses;

  @override
  ProviderListenable<AsyncValue<GoalStatus>> status(String goalId) =>
      classGoalStatusProvider(goalId);

  @override
  ProviderListenable<AsyncValue<List<GoalItem>>> itemsOf(String source) =>
      _classesOf(source);

  @override
  Future<Set<String>> doneOf(Read read, Iterable<String> ids) async {
    final all = {
      for (final c in await read(userStateDataSourceProvider).getCompletions())
        c.lectureId,
    };
    return {...ids.where(all.contains)};
  }

  @override
  Future<void> setDone(
    Read read,
    List<GoalItem> items, {
    required bool done,
    bool longAgo = false,
  }) async {
    final user = read(userStateDataSourceProvider);
    if (!done) return user.resetCompletions([for (final i in items) i.id]);
    for (final item in items) {
      await user.markCompleted(
        item.id,
        durationSeconds: item.seconds,
        at: longAgo ? GoalStatus.longAgo : null,
      );
    }
  }

  /// Plays it and stays where the listener is; its page, when it is what
  /// plays already.
  @override
  Future<bool> open(
    BuildContext context,
    WidgetRef ref,
    Goal goal,
    String itemId,
  ) async {
    final playing = ref.read(playingGoalProvider.notifier);
    final player = ref.read(playbackProvider.notifier);
    final now = ref.read(playbackProvider);
    if (now.currentLecture?.id == itemId && now.error == null) {
      unawaited(playing.set(goal.id));
      if (now.isPlaying) {
        jumpToTarget(context, UserTarget.lecture(itemId));
        return true;
      }
      // One that stands at its end is loaded again, to start over.
      if (!player.atEnd) {
        unawaited(player.play());
        return true;
      }
    }
    final Lecture lecture;
    try {
      lecture = await ref.read(contentDataSourceProvider).getLecture(itemId);
    } on Object {
      return false;
    }
    if (lecture.playableMedia == null) return false;
    unawaited(playing.set(goal.id));
    // Not waited for: what it opens with shows in the player.
    unawaited(player.load(lecture, inQueue: true));
    return true;
  }

  @override
  bool isCurrent(WidgetRef ref, String itemId) => ref.watch(
    playbackProvider.select(
      (s) => s.isPlaying && s.currentLecture?.id == itemId,
    ),
  );

  @override
  ProviderListenable<AsyncValue<ItemWords>> words(GoalItem item) =>
      _classWords(item.id);
}

final _classesOf = FutureProvider.autoDispose.family<List<GoalItem>, String>(
  (ref, page) => ref.watch(classesUnderProvider)(UserTarget.parseKey(page)),
);

final _classWords = FutureProvider.autoDispose.family<ItemWords, String>((
  ref,
  id,
) async {
  final words = ref.watch(interfaceWordsProvider);
  final lecture = await ref.watch(lectureProvider(id).future);
  return (
    title: lecture.title,
    subtitle: lecture.durationSeconds > 0
        ? formatLength(words, lecture.durationSeconds)
        : null,
  );
});

/// How far a goal of classes is. Works from what the goal and the listener's
/// own state have; the catalog is asked only what the next class is called.
final classGoalStatusProvider = FutureProvider.autoDispose
    .family<GoalStatus, String>((ref, goalId) async {
      final goal = ref.watch(goalProvider(goalId));
      if (goal == null) return const GoalStatus(total: 0, doneAt: {});
      final words = ref.watch(interfaceWordsProvider);
      final user = ref.watch(userStateDataSourceProvider);
      final content = ref.watch(contentDataSourceProvider);
      // Worked out again each minute of listening, and at a pause.
      final loaded = ref.watch(
        playbackProvider.select((s) => s.currentLecture?.id),
      );
      ref.watch(
        playbackProvider.select((s) => (s.isPlaying, s.position.inMinutes)),
      );
      final (completions, recents) = await (
        ref.watch(completionsListProvider.future),
        ref.watch(recentsProvider.future),
      ).wait;

      final byId = {for (final i in goal.items) i.id: i};
      final doneAt = {
        for (final c in completions)
          if (byId.containsKey(c.lectureId)) c.lectureId: c.completedAt,
      };

      // Classes begun, the latest first, and how much of each was heard.
      final heard = <String, int>{};
      for (final r in recents) {
        if (r.target case LectureUserTarget(:final id)
            when byId.containsKey(id) && !doneAt.containsKey(id)) {
          final saved = await user.getPlaybackPosition(id);
          if (saved != null) heard[id] = saved.position.inSeconds;
        }
      }

      // What is saved of the one loaded may be a little behind.
      final at = ref.read(playbackProvider).position.inSeconds;
      if (loaded != null &&
          at > 0 &&
          byId.containsKey(loaded) &&
          !doneAt.containsKey(loaded)) {
        heard[loaded] = at;
      }

      var left = 0;
      for (final item in goal.items) {
        if (doneAt.containsKey(item.id)) continue;
        left += (item.seconds - (heard[item.id] ?? 0)).clamp(0, item.seconds);
      }
      final since = GoalStatus.since();
      var lately = 0;
      for (final MapEntry(:key, :value) in doneAt.entries) {
        if (value.isAfter(since)) lately += byId[key]!.seconds;
      }

      Future<GoalNext?> next() async {
        final missing = <String>{};
        while (true) {
          final skipped = {
            ...doneAt,
            for (final id in missing) id: GoalStatus.longAgo,
          };
          final id = [
            if (loaded != null && byId.containsKey(loaded)) loaded,
            ...heard.keys,
            ?goal.nextAfterLast(skipped)?.id,
          ].where((id) => !skipped.containsKey(id)).firstOrNull;
          if (id == null) return null;
          try {
            final lecture = await content.getLecture(id);
            if (lecture.playableMedia != null) {
              final at = heard[id];
              return GoalNext(
                id,
                lecture.title,
                started: at != null || id == loaded,
                hint: at == null || lecture.durationSeconds <= at
                    ? null
                    : words.timeLeft(
                        formatLength(words, lecture.durationSeconds - at),
                      ),
              );
            }
          } on ContentNotFoundException {
            // One that a newer catalog no longer has.
          }
          missing.add(id);
        }
      }

      return GoalStatus(
        total: goal.items.length,
        doneAt: doneAt,
        next: await next(),
        left: left == 0 ? null : words.timeLeft(goalLength(words, left)),
        // Under a minute would read "0 min".
        lately: lately < 60
            ? null
            : words.heardLately(formatLength(words, lately)),
      );
    });

/// Plays a goal's classes one after another ([playingGoalProvider]).
class GoalQueue implements LectureQueue {
  GoalQueue(this._ref);

  final Ref _ref;

  Goal? get _goal {
    final id = _ref.read(playingGoalProvider);
    return id == null ? null : _ref.read(goalProvider(id));
  }

  @override
  bool holds(String lectureId) => _goal?.has(lectureId) ?? false;

  @override
  void leave() {
    if (_ref.read(playingGoalProvider) == null) return;
    unawaited(_ref.read(playingGoalProvider.notifier).set(null));
  }

  /// The next one not done, to the goal's end: what was left out on the way
  /// is for the listener to come back to.
  @override
  Future<Lecture?> after(String lectureId) async {
    final goal = _goal;
    if (goal == null) return null;
    final done = {
      for (final c
          in await _ref.read(userStateDataSourceProvider).getCompletions())
        c.lectureId,
    };
    final at = goal.items.indexWhere((i) => i.id == lectureId);
    for (final item in goal.items.skip(at + 1)) {
      if (done.contains(item.id)) continue;
      try {
        final lecture = await _ref
            .read(contentDataSourceProvider)
            .getLecture(item.id);
        if (lecture.playableMedia != null) return lecture;
      } on ContentNotFoundException {
        // One that a newer catalog no longer has.
      }
    }
    return null;
  }
}

/// Every class on a page of the library, and on the pages under it, in
/// order.
typedef ClassesUnder = Future<List<GoalItem>> Function(UserTarget page);

/// Walks the catalog; an app with a quicker way, or whose pages lead to the
/// same classes over and over, overrides it.
final classesUnderProvider = Provider<ClassesUnder>((ref) {
  final content = ref.watch(contentDataSourceProvider);
  return (page) => _walk(content, page);
});

Future<List<GoalItem>> _walk(ContentDataSource content, UserTarget page) async {
  final seen = <String>{};
  final found = <GoalItem>[];
  // Extra items are offered apart, so a goal of the page doesn't take them
  // in; a goal of one of them does.
  final extras = await isTargetEffectivelyExtra(content, page);

  void add(Lecture lecture) {
    if ((lecture.extra && !extras) || lecture.playableMedia == null) return;
    if (seen.add(UserTarget.lecture(lecture.id).key)) {
      found.add(GoalItem(lecture.id, seconds: lecture.durationSeconds.round()));
    }
  }

  Future<void> visit(UserTarget target) async {
    if (!seen.add(target.key)) return;
    if (target case SeriesUserTarget(:final id)) {
      (await content.getSeriesLectures(id)).forEach(add);
      return;
    }
    for (final child in await content.getChildren(target)) {
      switch (child) {
        case LectureChild(:final lecture):
          add(lecture);
        case SeriesChild(:final series) when extras || !series.extra:
          await visit(child.target);
        case SubTagChild(:final tag) when extras || !tag.extra:
          await visit(child.target);
        // A topic is not a part of the page: it leads across the catalog.
        default:
          break;
      }
    }
  }

  if (page case LectureUserTarget(:final id)) {
    final lecture = await content.getLecture(id);
    return [
      if (lecture.playableMedia != null)
        GoalItem(id, seconds: lecture.durationSeconds.round()),
    ];
  }
  await visit(page);
  return found;
}
