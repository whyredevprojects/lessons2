import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'infrastructure_providers.dart';
import 'progress_types.dart';

part 'progress_providers.g.dart';

// Home items are always top-level (parentId == null); this filter is
// defensive against sub-tags that might be surfaced on the home screen.
bool _isModule(NavigationTag tag) => tag.parentId == null;

@riverpod
Stream<List<CompletionItem>> completionsList(Ref ref) =>
    ref.watch(userStateDataSourceProvider).watchCompletions();

@riverpod
Stream<Set<String>> completedLectureIds(Ref ref) {
  final uds = ref.watch(userStateDataSourceProvider);
  return uds
      .watchCompletions()
      .map((items) => items.map((i) => i.lectureId).toSet());
}

@riverpod
bool isLectureCompleted(Ref ref, String lectureId) {
  final asyncIds = ref.watch(completedLectureIdsProvider);
  return asyncIds.value?.contains(lectureId) ?? false;
}

@riverpod
Future<List<NavigationTag>> progressTrackedTags(Ref ref) async {
  final ds = ref.watch(contentDataSourceProvider);
  final home = await ds.getHomeData();
  final navTagIds = home.topLevelItems
      .map((i) => i.target)
      .whereType<NavigationTagTarget>()
      .map((t) => t.tagId)
      .toList();
  final tags = await Future.wait(navTagIds.map(ds.getNavigationTag));
  return tags.where(_isModule).toList();
}

@riverpod
Future<List<String>> lectureIdsUnderTag(Ref ref, String tagId) async {
  final ds = ref.watch(contentDataSourceProvider);
  final result = <String>{};
  Future<void> walk(UserTarget target) async {
    final children = await ds.getChildren(target);
    for (final child in children) {
      switch (child) {
        case LectureChild(:final lecture):
          result.add(lecture.id);
        case SeriesChild(:final series):
          final lectures = await ds.getSeriesLectures(series.id);
          result.addAll(lectures.map((l) => l.id));
        case SubTagChild(:final tag):
          await walk(UserTarget.navigationTag(tag.id));
        case MetaTagChild():
          // MetaTagChild resolves by tag semantics, not the lecture tree;
          // intentionally excluded from progress denominators.
          break;
      }
    }
  }

  await walk(UserTarget.navigationTag(tagId));
  return result.toList();
}

@riverpod
Future<TagProgressStats> tagProgress(Ref ref, String tagId) async {
  final lectureIds = await ref.watch(lectureIdsUnderTagProvider(tagId).future);
  final completedIds = await ref.watch(completedLectureIdsProvider.future);
  final completions = await ref.watch(completionsListProvider.future);
  final completedInScope = lectureIds.where(completedIds.contains).toSet();
  final totalListened = CompletionEngine.totalListenedDuration(
    completions.where((c) => completedInScope.contains(c.lectureId)),
  );
  return TagProgressStats(
    tagId: tagId,
    totalLectures: lectureIds.length,
    completedCount: completedInScope.length,
    percent: CompletionEngine.completionPercent(lectureIds, completedIds),
    totalListened: totalListened,
  );
}

@riverpod
Future<ProgressSummary> progressSummary(Ref ref) async {
  final completions = await ref.watch(completionsListProvider.future);
  return ProgressSummary(
    totalCompleted: completions.length,
    totalListened: CompletionEngine.totalListenedDuration(completions),
  );
}

@riverpod
Future<Lecture?> nextUpForSeries(Ref ref, String seriesId) async {
  final completed = await ref.watch(completedLectureIdsProvider.future);
  final lectures =
      await ref.watch(contentDataSourceProvider).getSeriesLectures(seriesId);
  return CompletionEngine.nextUnplayed(lectures, completed);
}
