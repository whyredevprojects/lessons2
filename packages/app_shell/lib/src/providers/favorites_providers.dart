import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'infrastructure_providers.dart';

part 'favorites_providers.g.dart';

@riverpod
class FavoritesNotifier extends _$FavoritesNotifier {
  @override
  Stream<List<FavoriteItem>> build() {
    return ref.watch(userStateDataSourceProvider).watchFavorites();
  }

  Future<void> add(
    UserTarget target,
    String title, {
    List<BreadcrumbRef> breadcrumbs = const [],
  }) => ref
      .read(userStateDataSourceProvider)
      .addFavorite(target, title, breadcrumbs: breadcrumbs);

  Future<void> remove(UserTarget target) =>
      ref.read(userStateDataSourceProvider).removeFavorite(target);
}

@riverpod
Stream<bool> isFavorited(Ref ref, UserTarget target) {
  return ref.watch(userStateDataSourceProvider).watchFavorite(target);
}
