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
    LectureUserTarget(:final id) =>
      _leafAncestors(ds, (await ds.getLecture(id)).parentId),
    SeriesUserTarget(:final id) =>
      _leafAncestors(ds, (await ds.getSeries(id)).parentId),
    MetaTagUserTarget(:final id) => _metaTagChain(ds, id),
  };
}

Future<List<NavigationCrumb>> _navTagChain(
  ContentDataSource ds,
  String tagId, {
  Set<String>? visited,
}) async {
  visited ??= <String>{};
  if (!visited.add(tagId)) return const [];
  final tag = await ds.getNavigationTag(tagId);
  final crumb = NavigationCrumb(
    title: tag.title,
    target: NavigationChild.subTag(tag),
  );
  if (tag.parentId == null) return [crumb];
  final ancestors = await _navTagChain(ds, tag.parentId!, visited: visited);
  return [...ancestors, crumb];
}

Future<List<NavigationCrumb>> _leafAncestors(
  ContentDataSource ds,
  String? parentId,
) async {
  if (parentId == null) return [];
  return _navTagChain(ds, parentId);
}

Future<List<NavigationCrumb>> _metaTagChain(
  ContentDataSource ds,
  String metaTagId,
) async {
  final tag = await ds.getMetaTag(metaTagId);
  return [
    NavigationCrumb(title: tag.title, target: NavigationChild.metaTag(tag)),
  ];
}
