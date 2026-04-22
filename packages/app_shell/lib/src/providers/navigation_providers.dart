import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'infrastructure_providers.dart';

part 'navigation_providers.g.dart';

@riverpod
Future<List<NavigationChild>> navigationChildren(Ref ref, UserTarget target) {
  return ref.watch(contentDataSourceProvider).getChildren(target);
}

@riverpod
Future<List<NavigationCrumb>> breadcrumbs(Ref ref, List<UserTarget> targets) {
  return ref.watch(contentDataSourceProvider).resolveTags(targets);
}
