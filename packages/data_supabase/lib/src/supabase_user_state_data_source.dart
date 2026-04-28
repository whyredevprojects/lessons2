import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'json_helpers.dart';

/// Direct Supabase implementation of [UserStateDataSource].
///
/// Reads/writes directly to Supabase tables. Streams emit a single value
/// (no realtime — deferred to a future iteration). All calls require an
/// authenticated user; operations silently no-op when unauthenticated.
class SupabaseUserStateDataSource implements UserStateDataSource {
  final SupabaseClient _supabase;
  final String _appId;

  SupabaseUserStateDataSource({
    required SupabaseClient supabase,
    required String appId,
  }) : _supabase = supabase,
       _appId = appId;

  String? get _userId => _supabase.auth.currentUser?.id;

  // --- Favorites ---

  @override
  Future<List<FavoriteItem>> getFavorites() async {
    final uid = _userId;
    if (uid == null) return [];
    final rows = await _supabase
        .from('favorites')
        .select()
        .eq('user_id', uid)
        .eq('app_id', _appId);
    return rows.map(favoriteFromRow).toList();
  }

  @override
  Stream<List<FavoriteItem>> watchFavorites() =>
      Stream.fromFuture(getFavorites());

  @override
  Stream<bool> watchFavorite(UserTarget target) => watchFavorites()
      .map((list) => list.any((f) => f.targetKey == target.key));

  @override
  Future<void> addFavorite(
    UserTarget target,
    String displayTitle, {
    List<BreadcrumbRef> breadcrumbs = const [],
  }) async {
    final uid = _userId;
    if (uid == null) return;
    await _supabase.from('favorites').upsert({
      'user_id': uid,
      'app_id': _appId,
      'target_key': target.key,
      'title': displayTitle,
      'saved_at': DateTime.now().toUtc().toIso8601String(),
      'breadcrumbs': breadcrumbs.map(breadcrumbToJson).toList(),
    });
  }

  @override
  Future<void> removeFavorite(UserTarget target) async {
    final uid = _userId;
    if (uid == null) return;
    await _supabase
        .from('favorites')
        .delete()
        .eq('user_id', uid)
        .eq('app_id', _appId)
        .eq('target_key', target.key);
  }

  @override
  Future<bool> isFavorited(UserTarget target) async {
    final uid = _userId;
    if (uid == null) return false;
    final rows = await _supabase
        .from('favorites')
        .select('target_key')
        .eq('user_id', uid)
        .eq('app_id', _appId)
        .eq('target_key', target.key);
    return rows.isNotEmpty;
  }

  // --- Recents ---

  @override
  Future<List<RecentItem>> getRecentItems() async {
    final uid = _userId;
    if (uid == null) return [];
    final rows = await _supabase
        .from('recents')
        .select()
        .eq('user_id', uid)
        .eq('app_id', _appId)
        .order('played_at', ascending: false)
        .limit(30);
    return rows.map(recentFromRow).toList();
  }

  @override
  Stream<List<RecentItem>> watchRecents() =>
      Stream.fromFuture(getRecentItems());

  @override
  Future<void> recordRecent(
    UserTarget target,
    String displayTitle, {
    List<BreadcrumbRef> breadcrumbs = const [],
  }) async {
    final uid = _userId;
    if (uid == null) return;
    await _supabase.from('recents').upsert({
      'user_id': uid,
      'app_id': _appId,
      'target_key': target.key,
      'title': displayTitle,
      'played_at': DateTime.now().toUtc().toIso8601String(),
      'breadcrumbs': breadcrumbs.map(breadcrumbToJson).toList(),
    });
  }

  // --- Playback positions ---

  @override
  Future<PlaybackPositionItem?> getPlaybackPosition(String lectureId) async {
    final uid = _userId;
    if (uid == null) return null;
    final rows = await _supabase
        .from('playback_positions')
        .select()
        .eq('user_id', uid)
        .eq('app_id', _appId)
        .eq('lecture_id', lectureId);
    if (rows.isEmpty) return null;
    return playbackPositionFromRow(rows.first);
  }

  @override
  Stream<PlaybackPositionItem?> watchPlaybackPosition(String lectureId) =>
      Stream.fromFuture(getPlaybackPosition(lectureId));

  @override
  Future<void> savePlaybackPosition(
    String lectureId,
    Duration position, {
    Duration? duration,
  }) async {
    final uid = _userId;
    if (uid == null) return;
    await _supabase.from('playback_positions').upsert({
      'user_id': uid,
      'app_id': _appId,
      'lecture_id': lectureId,
      'position_ms': position.inMilliseconds,
      'duration_ms': duration?.inMilliseconds,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> clearPlaybackPosition(String lectureId) async {
    final uid = _userId;
    if (uid == null) return;
    await _supabase
        .from('playback_positions')
        .delete()
        .eq('user_id', uid)
        .eq('app_id', _appId)
        .eq('lecture_id', lectureId);
  }

  // --- Preferences (local-only; not synced) ---

  @override
  Future<bool> getAutoplayNext() async => true;

  @override
  Future<void> setAutoplayNext(bool value) async {}

  @override
  Stream<bool> watchAutoplayNext() => const Stream.empty();
}
