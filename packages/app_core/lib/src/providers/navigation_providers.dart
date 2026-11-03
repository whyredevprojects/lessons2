import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'infrastructure_providers.dart';

part 'navigation_providers.g.dart';

@riverpod
Future<List<NavigationChild>> navigationChildren(Ref ref, UserTarget target) {
  return ref.watch(contentDataSourceProvider).getChildren(target);
}

@riverpod
Future<List<NavigationCrumb>> breadcrumbs(Ref ref, UserTarget destination) {
  final ds = ref.watch(contentDataSourceProvider);
  return _buildCrumbChain(ds, destination);
}

Future<List<NavigationCrumb>> _buildCrumbChain(
  ContentDataSource ds,
  UserTarget destination,
) async {
  return switch (destination) {
    NavigationTagUserTarget(:final id) => _navTagChain(ds, id),
    LectureUserTarget(:final id) => _lectureChain(ds, id),
    SeriesUserTarget(:final id) => _seriesChain(ds, id),
    MetaTagUserTarget(:final id) => _metaTagChain(ds, id),
  };
}

/// Walks up the NavigationTag tree, returning [ancestors..., self].
Future<List<NavigationCrumb>> _ancestorChain(
  ContentDataSource ds,
  String tagId, {
  Set<String>? visited,
}) async {
  visited ??= <String>{};
  if (!visited.add(tagId)) return const [];
  final tag = await ds.getNavigationTag(tagId);
  final crumb = NavigationCrumb(target: NavigationChild.subTag(tag));
  if (tag.parentId == null) return [crumb];
  final ancestors = await _ancestorChain(ds, tag.parentId!, visited: visited);
  return [...ancestors, crumb];
}

Future<List<NavigationCrumb>> _navTagChain(
  ContentDataSource ds,
  String tagId,
) => _ancestorChain(ds, tagId);

Future<List<NavigationCrumb>> _seriesChain(
  ContentDataSource ds,
  String seriesId,
) async {
  final series = await ds.getSeries(seriesId);
  final crumb = NavigationCrumb(target: NavigationChild.series(series));
  if (series.parentId == null) return [crumb];
  final ancestors = await _ancestorChain(ds, series.parentId!);
  return [...ancestors, crumb];
}

Future<List<NavigationCrumb>> _lectureChain(
  ContentDataSource ds,
  String lectureId,
) async {
  final lecture = await ds.getLecture(lectureId);
  final crumb = NavigationCrumb(target: NavigationChild.lecture(lecture));
  if (lecture.parentId == null) return [crumb];

  // Disambiguate: lecture.parentId may be a Series or a NavigationTag.
  // A Series is the parent iff getSeries succeeds and the series contains
  // this lecture (belt-and-braces guard against id collision).
  try {
    final series = await ds.getSeries(lecture.parentId!);
    if (series.lectureRefs.contains(lectureId)) {
      final ancestors = await _seriesChain(ds, series.id);
      return [...ancestors, crumb];
    }
  } catch (_) {
    // Not a series id — fall through to NavTag branch.
  }

  final ancestors = await _ancestorChain(ds, lecture.parentId!);
  return [...ancestors, crumb];
}

Future<List<NavigationCrumb>> _metaTagChain(
  ContentDataSource ds,
  String metaTagId,
) async {
  final tag = await ds.getMetaTag(metaTagId);
  return [NavigationCrumb(target: NavigationChild.metaTag(tag))];
}
