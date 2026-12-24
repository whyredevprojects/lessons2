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
  final navTagIds = home.allTopLevelItems
      .map((i) => i.target)
      .whereType<NavigationTagTarget>()
      .map((t) => t.tagId)
      .toSet(); // areas may share a tag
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
// `packages/app_core/CLAUDE.md` ("Progress denominators") for the
// product rationale.
//
// Extra items (behind "More") stay out of a non-extra module: its extra
// sub-tags, series and lectures are not indexed, so they count neither
// toward its totals nor its "Next up", and completing one does not start
// it. An extra module counts everything in it. Extras are never nested, so
// inside a non-extra module the literal flag is the effective one.

/// In-memory index built once per app session over all progress-tracked
/// modules. Un-started modules pay only their share of this single tree
/// walk — no per-module providers are evaluated for them afterward.
class ProgressIndex {
  ProgressIndex({
    required this.lecturesByModule,
    required this.moduleByLecture,
  });

  /// Ordered list of lectures reachable under each module tag id.
  final Map<String, List<Lecture>> lecturesByModule;

  /// Reverse map: lectureId → module tag id. If a lecture is reachable from
  /// more than one module, the first module in `progressTrackedTags` order
  /// wins. Modules are disjoint in current data; this rule is only relevant
  /// if that ever changes.
  final Map<String, String> moduleByLecture;
}

@Riverpod(keepAlive: true)
Future<ProgressIndex> progressIndex(Ref ref) async {
  final ds = ref.watch(contentDataSourceProvider);
  final modules = await ref.watch(progressTrackedTagsProvider.future);

  final lecturesByModule = <String, List<Lecture>>{};
  final moduleByLecture = <String, String>{};

  Future<void> walk(
    String moduleId,
    UserTarget target,
    LinkedHashMap<String, Lecture> seen, {
    required bool skipExtras,
  }) async {
    final children = await ds.getChildren(target);
    for (final child in children) {
      if (skipExtras && child.extra) continue;
      switch (child) {
        case LectureChild(:final lecture):
          seen.putIfAbsent(lecture.id, () => lecture);
          moduleByLecture.putIfAbsent(lecture.id, () => moduleId);
        case SeriesChild(:final series):
          final lectures = await ds.getSeriesLectures(series.id);
          for (final l in lectures) {
            if (skipExtras && l.extra) continue;
            seen.putIfAbsent(l.id, () => l);
            moduleByLecture.putIfAbsent(l.id, () => moduleId);
          }
        case SubTagChild(:final tag):
          await walk(
            moduleId,
            UserTarget.navigationTag(tag.id),
            seen,
            skipExtras: skipExtras,
          );
        case MetaTagChild():
          break;
      }
    }
  }

  // Sequential: first-reachable-module wins for moduleByLecture.
  // Parallelizing with Future.wait would race on putIfAbsent.
  for (final module in modules) {
    final seen = LinkedHashMap<String, Lecture>();
    await walk(
      module.id,
      UserTarget.navigationTag(module.id),
      seen,
      skipExtras: !module.extra,
    );
    lecturesByModule[module.id] = seen.values.toList();
  }

  return ProgressIndex(
    lecturesByModule: lecturesByModule,
    moduleByLecture: moduleByLecture,
  );
}

/// Set of module tag IDs that the user has at least one completion in.
@riverpod
Future<Set<String>> startedModuleIds(Ref ref) async {
  final index = await ref.watch(progressIndexProvider.future);
  final completions = await ref.watch(completionsListProvider.future);
  final started = <String>{};
  for (final completion in completions) {
    final moduleId = index.moduleByLecture[completion.lectureId];
    if (moduleId != null) started.add(moduleId);
  }
  return started;
}

@riverpod
Future<List<String>> lectureIdsUnderTag(Ref ref, String tagId) async {
  final index = await ref.watch(progressIndexProvider.future);
  return (index.lecturesByModule[tagId] ?? const []).map((l) => l.id).toList();
}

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
  final index = await ref.watch(progressIndexProvider.future);
  final lectures = index.lecturesByModule[tagId] ?? const [];
  final completed = await ref.watch(completedLectureIdsProvider.future);
  return CompletionEngine.nextUnplayed(lectures, completed);
}
