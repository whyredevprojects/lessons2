import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'infrastructure_providers.dart';

part 'home_providers.g.dart';

@riverpod
Future<HomeData> homeData(Ref ref) {
  return ref.watch(contentDataSourceProvider).getHomeData();
}

/// The catalog area being browsed; null while the catalog loads, when it
/// has no areas, and until the listener chooses one.
