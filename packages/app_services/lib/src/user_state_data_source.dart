import 'package:data_models/data_models.dart';

abstract interface class UserStateDataSource {
  Future<List<FavoriteItem>> getFavorites();
  Stream<List<FavoriteItem>> watchFavorites();
  Stream<bool> watchFavorite(UserTarget target);
  Future<void> addFavorite(
    UserTarget target,
    String displayTitle, {
    List<BreadcrumbRef> breadcrumbs = const [],
  });
  Future<void> removeFavorite(UserTarget target);
  Future<bool> isFavorited(UserTarget target);
  Future<List<RecentItem>> getRecentItems();
  Stream<List<RecentItem>> watchRecents();
  Future<void> recordRecent(
    UserTarget target,
    String displayTitle, {
    List<BreadcrumbRef> breadcrumbs = const [],
  });
  Future<PlaybackPositionItem?> getPlaybackPosition(String lectureId);
  Stream<PlaybackPositionItem?> watchPlaybackPosition(String lectureId);
  Future<void> savePlaybackPosition(
    String lectureId,
    Duration position, {
    required Duration duration,
  });
  Future<void> clearPlaybackPosition(String lectureId);
  Future<bool> getAutoplayNext();
  Future<void> setAutoplayNext(bool value);
  Stream<bool> watchAutoplayNext();
}
