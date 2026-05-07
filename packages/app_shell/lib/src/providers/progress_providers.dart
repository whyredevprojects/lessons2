import 'dart:collection';

import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'infrastructure_providers.dart';
import 'progress_types.dart';

part 'progress_providers.g.dart';

// No-op today — `progressTrackedTags` already pulls only top-level items
// (home-screen nav tags). Kept as the natural seam for future per-module
// rules (e.g., must have nav children, must be tagged as a "module").
bool _isModule(NavigationTag tag) => tag.parentId == null;

/// The single Hive watch on the completions box. Every other completion-
/// derived provider in this file is computed from this one so the UI never
/// opens more than one box.watch() subscription regardless of how many
/// progress widgets are mounted.
@riverpod
Stream<List<CompletionItem>> completionsList(Ref ref) =>
    ref.watch(userStateDataSourceProvider).watchCompletions();

@riverpod
Future<Set<String>> completedLectureIds(Ref ref) async {
  final completions = await ref.watch(completionsListProvider.future);
  return completions.map((i) => i.lectureId).toSet();
}

@riverpod
Stream<bool> isLectureCompleted(Ref ref, String lectureId) =>
    ref.watch(userStateDataSourceProvider).watchCompleted(lectureId);

@riverpod
Future<List<NavigationTag>> progressTrackedTags(Ref ref) async {
  final ds = ref.watch(contentDataSourceProvider);
  final home = await ds.getHomeData();
  final navTagIds =
      home.topLevelItems
          .map((i) => i.target)
          .whereType<NavigationTagTarget>()
          .map((t) => t.tagId)
          .toList();
  final tags = await Future.wait(navTagIds.map(ds.getNavigationTag));
  return tags.where(_isModule).toList();
}

// Progress denominator policy: a lecture counts toward a tag's denominator
// only if it is reachable through the navigation tree (sub-tags / series /
// direct lecture children). MetaTagChild is intentionally skipped — meta
// tags are cross-cutting filters (speaker, topic, …), and counting them
// would let one lecture inflate the denominators of every meta-tagged
// dimension it belongs to. A meta-only lecture (one not reachable through
// any navigation tag) is silently excluded from progress; if it should
// count, surface it through the navigation tree as well. See
// `packages/app_shell/CLAUDE.md` ("Progress denominators") for the
// product rationale.
@riverpod
Future<List<Lecture>> _lecturesUnderTag(Ref ref, String tagId) async {
  final ds = ref.watch(contentDataSourceProvider);
  final seen = LinkedHashMap<String, Lecture>();
  Future<void> walk(UserTarget target) async {
    final children = await ds.getChildren(target);
    for (final child in children) {
      switch (child) {
        case LectureChild(:final lecture):
          seen.putIfAbsent(lecture.id, () => lecture);
        case SeriesChild(:final series):
          final lectures = await ds.getSeriesLectures(series.id);
          for (final l in lectures) seen.putIfAbsent(l.id, () => l);
        case SubTagChild(:final tag):
          await walk(UserTarget.navigationTag(tag.id));
        case MetaTagChild():
          break;
      }
    }
  }

  await walk(UserTarget.navigationTag(tagId));
  return seen.values.toList();
}

@riverpod
Future<List<String>> lectureIdsUnderTag(Ref ref, String tagId) async =>
    (await ref.watch(
      _lecturesUnderTagProvider(tagId).future,
    )).map((l) => l.id).toList();

@riverpod
Future<TagProgressStats> tagProgress(Ref ref, String tagId) async {
  final lectureIds = await ref.watch(lectureIdsUnderTagProvider(tagId).future);
  final completions = await ref.watch(completionsListProvider.future);
  final completedIds = completions.map((c) => c.lectureId).toSet();
  final completedInScope = lectureIds.where(completedIds.contains).toSet();
  final totalCompletedLength = CompletionEngine.totalCompletedLectureLength(
    completions.where((c) => completedInScope.contains(c.lectureId)),
  );
  return TagProgressStats(
    tagId: tagId,
    totalLectures: lectureIds.length,
    completedCount: completedInScope.length,
    percent: CompletionEngine.completionPercent(lectureIds, completedIds),
    totalCompletedLength: totalCompletedLength,
  );
}

@riverpod
Future<ProgressSummary> progressSummary(Ref ref) async {
  final completions = await ref.watch(completionsListProvider.future);
  return ProgressSummary(
    totalCompleted: completions.length,
    totalCompletedLength: CompletionEngine.totalCompletedLectureLength(
      completions,
    ),
  );
}

@riverpod
Future<Lecture?> nextUpForSeries(Ref ref, String seriesId) async {
  final completed = await ref.watch(completedLectureIdsProvider.future);
  final lectures = await ref
      .watch(contentDataSourceProvider)
      .getSeriesLectures(seriesId);
  return CompletionEngine.nextUnplayed(lectures, completed);
}

@riverpod
Future<Lecture?> nextUpLectureForTag(Ref ref, String tagId) async {
  final lectures = await ref.watch(_lecturesUnderTagProvider(tagId).future);
  final completed = await ref.watch(completedLectureIdsProvider.future);
  return CompletionEngine.nextUnplayed(lectures, completed);
}
