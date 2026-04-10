import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'infrastructure_providers.dart';

part 'home_providers.g.dart';

@riverpod
Future<HomeData> homeData(Ref ref) {
  return ref.watch(contentDataSourceProvider).getHomeData();
}
