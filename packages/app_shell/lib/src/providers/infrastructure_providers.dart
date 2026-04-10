import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'infrastructure_providers.g.dart';

@riverpod
ContentDataSource contentDataSource(Ref ref) {
  throw UnimplementedError('Must be overridden in ProviderScope');
}

@riverpod
UserStateDataSource userStateDataSource(Ref ref) {
  throw UnimplementedError('Must be overridden in ProviderScope');
}
