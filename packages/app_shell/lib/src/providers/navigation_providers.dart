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
    MetaTagUserTarget() => ds.resolveTags([destination]),
  };
}

Future<List<NavigationCrumb>> _navTagChain(
  ContentDataSource ds,
  String tagId,
) async {
  final crumbs = await ds.resolveTags([UserTarget.navigationTag(tagId)]);
  if (crumbs.isEmpty) return [];
  final crumb = crumbs.first;
  final String? parentId = switch (crumb.target) {
    SubTagChild(:final tag) => tag.parentId,
    _ => null,
  };
  if (parentId == null) return [crumb];
  final ancestors = await _navTagChain(ds, parentId);
  return [...ancestors, crumb];
}

Future<List<NavigationCrumb>> _leafAncestors(
  ContentDataSource ds,
  String? parentId,
) async {
  if (parentId == null) return [];
  return _navTagChain(ds, parentId);
}
