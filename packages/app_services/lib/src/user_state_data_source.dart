import 'package:data_models/data_models.dart';

abstract interface class UserStateDataSource {
  Future<List<FavoriteItem>> getFavorites();
  Stream<List<FavoriteItem>> watchFavorites();
  Stream<bool> watchFavorite(UserTarget target);
  Future<void> addFavorite(UserTarget target, String displayTitle);
  Future<void> removeFavorite(UserTarget target);
  Future<bool> isFavorited(UserTarget target);
  Future<List<RecentItem>> getRecentItems();
  Stream<List<RecentItem>> watchRecents();
  Stream<bool> watchRecent(UserTarget target);
  Future<void> recordRecent(UserTarget target, String displayTitle);
  Future<void> removeRecent(UserTarget target);
  Future<PlaybackPositionItem?> getPlaybackPosition(String lectureId);
  Stream<PlaybackPositionItem?> watchPlaybackPosition(String lectureId);
  Future<void> savePlaybackPosition(
    String lectureId,
    Duration position, {
    required Duration duration,
  });
  Future<void> clearPlaybackPosition(String lectureId);
  AppSettings get appSettings;
  Future<void> updateAppSettings(AppSettings settings);
  Stream<AppSettings> watchAppSettings();

  /// Idempotent: if [lectureId] is already completed, the existing
  /// [completedAt] and [durationSeconds] are kept (later calls are no-ops).
  /// [at] is when it was completed, by default now.
  Future<void> markCompleted(
    String lectureId, {
    required int durationSeconds,
    DateTime? at,
  });
  Future<void> markUncompleted(String lectureId);
  Future<bool> isCompleted(String lectureId);
  Stream<bool> watchCompleted(String lectureId);
  Future<List<CompletionItem>> getCompletions();
  Stream<List<CompletionItem>> watchCompletions();
  Future<void> resetCompletions(List<String> lectureIds);
}
