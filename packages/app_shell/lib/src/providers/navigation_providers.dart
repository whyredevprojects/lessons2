import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'infrastructure_providers.dart';

part 'navigation_providers.g.dart';

@riverpod
Future<List<NavigationChild>> navigationChildren(Ref ref, String tagId) {
  return ref.watch(contentDataSourceProvider).getChildren(tagId);
}

@riverpod
Future<List<NavigationCrumb>> breadcrumbs(Ref ref, List<String> tagIds) {
  return ref.watch(contentDataSourceProvider).resolveTags(tagIds);
}

/// Derives the canonical ancestor tag IDs (root → leaf, excluding [target])
/// for any [UserTarget]. Used as a fallback so pages reached via direct
/// routes (e.g. from Favorites/Recents) still show a breadcrumb trail.
///
/// Picks the "primary" parent at each level by sorting on
/// `(displayOrder, parentId)`, and guards against missing parents and cycles.
@riverpod
Future<List<String>> primaryAncestry(Ref ref, UserTarget target) async {
  final source = ref.watch(contentDataSourceProvider);

  final List<ParentRef> initialParents;
  switch (target) {
    case LectureUserTarget(:final id):
      final lecture = await source.getLecture(id);
      initialParents = lecture.navigationTags;
    case SeriesUserTarget(:final id):
      final series = await source.getSeries(id);
      initialParents = series.navigationTags;
    case NavigationTagUserTarget(:final id):
      final crumbs = await _safeResolve(source, [id]);
      if (crumbs.isEmpty) return const [];
      final tag = (crumbs.single.target as SubTagChild).tag;
      initialParents = tag.parentRefs;
    case MetaTagUserTarget():
      return const [];
  }

  final chain = <String>[]; // leaf-first while building
  final visited = <String>{};
  var nextParents = _sortedPrimary(initialParents);

  while (nextParents.isNotEmpty) {
    final parentId = nextParents.first.parentId;
    if (!visited.add(parentId)) break;
    chain.add(parentId);

    final crumbs = await _safeResolve(source, [parentId]);
    if (crumbs.isEmpty) break;
    final parentTag = (crumbs.single.target as SubTagChild).tag;
    nextParents = _sortedPrimary(parentTag.parentRefs);
  }

  return chain.reversed.toList(growable: false);
}

List<ParentRef> _sortedPrimary(List<ParentRef> refs) {
  if (refs.isEmpty) return const [];
  return [...refs]..sort((a, b) {
    final byOrder = a.displayOrder.compareTo(b.displayOrder);
    return byOrder != 0 ? byOrder : a.parentId.compareTo(b.parentId);
  });
}

Future<List<NavigationCrumb>> _safeResolve(
  ContentDataSource source,
  List<String> ids,
) async {
  try {
    return await source.resolveTags(ids);
  } on ArgumentError {
    return const [];
  }
}
