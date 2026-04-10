import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
