import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'infrastructure_providers.dart';

part 'recents_providers.g.dart';

@riverpod
class RecentsNotifier extends _$RecentsNotifier {
  @override
  Stream<List<RecentItem>> build() {
    return ref.watch(userStateDataSourceProvider).watchRecents();
  }

  Future<void> record(UserTarget target, String title) =>
      ref.read(userStateDataSourceProvider).recordRecent(target, title);

  Future<void> remove(UserTarget target) =>
      ref.read(userStateDataSourceProvider).removeRecent(target);
}

@riverpod
Stream<bool> isRecent(Ref ref, UserTarget target) {
  return ref.watch(userStateDataSourceProvider).watchRecent(target);
}
