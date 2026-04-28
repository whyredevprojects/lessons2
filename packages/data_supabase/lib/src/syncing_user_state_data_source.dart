import 'dart:async';

import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'json_helpers.dart';

/// Offline-first decorator that wraps [LocalUserStateDataSource].
///
/// All reads and streams come from local Hive — reactions are immediate.
/// All writes go to Hive first, then fire background Supabase upserts.
/// On sign-in, remote rows are pulled and merged into local, then any
/// local-only rows are pushed to Supabase.
class SyncingUserStateDataSource implements UserStateDataSource {
  final LocalUserStateDataSource _local;
  final SupabaseClient _supabase;
  final String _appId;

  StreamSubscription<AuthState>? _authSub;

  SyncingUserStateDataSource({
    required LocalUserStateDataSource local,
    required SupabaseClient supabase,
    required String appId,
  }) : _local = local,
       _supabase = supabase,
       _appId = appId {
    _authSub = _supabase.auth.onAuthStateChange.listen(_handleAuthChange);
  }

  void dispose() {
    _authSub?.cancel();
  }

  String? get _userId => _supabase.auth.currentUser?.id;

  void _handleAuthChange(AuthState state) {
    if (state.event == AuthChangeEvent.signedIn) {
      final uid = state.session?.user.id;
      if (uid != null) unawaited(_pullMergeAndPush(uid));
    }
  }

  // --- Pull-merge on sign-in ---

  Future<void> _pullMergeAndPush(String userId) async {
    try {
      await _pullFavorites(userId);
      await _pullRecents(userId);
      await _pullPositions(userId);
      await _pushLocalFavorites(userId);
      await _pushLocalRecents(userId);
      await _pushLocalPositions(userId);
    } catch (e) {
      logSupabaseError('SyncingUserStateDataSource._pullMergeAndPush', e);
    }
  }

  Future<void> _pullFavorites(String userId) async {
    final rows = await _supabase
        .from('favorites')
        .select()
        .eq('user_id', userId)
        .eq('app_id', _appId);
    for (final row in rows) {
      final item = favoriteFromRow(row);
      await _local.addFavoriteRaw(item);
    }
  }

  Future<void> _pullRecents(String userId) async {
    final rows = await _supabase
        .from('recents')
        .select()
        .eq('user_id', userId)
        .eq('app_id', _appId);
    for (final row in rows) {
      final item = recentFromRow(row);
      await _local.recordRecentRaw(item);
    }
  }

  Future<void> _pullPositions(String userId) async {
    final rows = await _supabase
        .from('playback_positions')
        .select()
        .eq('user_id', userId)
        .eq('app_id', _appId);
    for (final row in rows) {
      final item = playbackPositionFromRow(row);
      final existing = await _local.getPlaybackPosition(item.lectureId);
      if (existing == null || item.updatedAt.isAfter(existing.updatedAt)) {
        await _local.savePlaybackPositionRaw(item);
      }
    }
  }

  // --- Push local-only rows after pull ---

  Future<void> _pushLocalFavorites(String userId) async {
    final remoteRows = await _supabase
        .from('favorites')
        .select('target_key')
        .eq('user_id', userId)
        .eq('app_id', _appId);
    final remoteKeys = {
      for (final r in remoteRows) r['target_key'] as String,
    };
    final localFavs = await _local.getFavorites();
    for (final fav in localFavs) {
      if (!remoteKeys.contains(fav.targetKey)) {
        await _supabase.from('favorites').upsert({
          'user_id': userId,
          'app_id': _appId,
          'target_key': fav.targetKey,
          'title': fav.title,
          'saved_at': fav.savedAt.toUtc().toIso8601String(),
          'breadcrumbs': fav.breadcrumbs.map(breadcrumbToJson).toList(),
        });
      }
    }
  }

  Future<void> _pushLocalRecents(String userId) async {
    final remoteRows = await _supabase
        .from('recents')
        .select('target_key')
        .eq('user_id', userId)
        .eq('app_id', _appId);
    final remoteKeys = {
      for (final r in remoteRows) r['target_key'] as String,
    };
    final localRecents = await _local.getRecentItems();
    for (final recent in localRecents) {
      if (!remoteKeys.contains(recent.targetKey)) {
        await _supabase.from('recents').upsert({
          'user_id': userId,
          'app_id': _appId,
          'target_key': recent.targetKey,
          'title': recent.title,
          'played_at': recent.playedAt.toUtc().toIso8601String(),
          'breadcrumbs': recent.breadcrumbs.map(breadcrumbToJson).toList(),
        });
      }
    }
  }

  Future<void> _pushLocalPositions(String userId) async {
    final remoteRows = await _supabase
        .from('playback_positions')
        .select('lecture_id')
        .eq('user_id', userId)
        .eq('app_id', _appId);
    final remoteLectureIds = {
      for (final r in remoteRows) r['lecture_id'] as String,
    };
    final localPositions = await _local.getAllPlaybackPositions();
    for (final pos in localPositions) {
      if (!remoteLectureIds.contains(pos.lectureId)) {
        await _supabase.from('playback_positions').upsert({
          'user_id': userId,
          'app_id': _appId,
          'lecture_id': pos.lectureId,
          'position_ms': pos.position.inMilliseconds,
          'duration_ms': pos.duration?.inMilliseconds,
          'updated_at': pos.updatedAt.toUtc().toIso8601String(),
        });
      }
    }
  }

  // --- Background upsert helpers ---

  Future<void> _bgUpsertFavorite(UserTarget target, String title,
      {required List<BreadcrumbRef> breadcrumbs,
      required DateTime savedAt}) async {
    final uid = _userId;
    if (uid == null) return;
    try {
      await _supabase.from('favorites').upsert({
        'user_id': uid,
        'app_id': _appId,
        'target_key': target.key,
        'title': title,
        'saved_at': savedAt.toUtc().toIso8601String(),
        'breadcrumbs': breadcrumbs.map(breadcrumbToJson).toList(),
      });
    } catch (e) {
      logSupabaseError('_bgUpsertFavorite', e);
    }
  }

  Future<void> _bgDeleteFavorite(UserTarget target) async {
    final uid = _userId;
    if (uid == null) return;
    try {
      await _supabase
          .from('favorites')
          .delete()
          .eq('user_id', uid)
          .eq('app_id', _appId)
          .eq('target_key', target.key);
    } catch (e) {
      logSupabaseError('_bgDeleteFavorite', e);
    }
  }

  Future<void> _bgUpsertRecent(UserTarget target, String title,
      {required List<BreadcrumbRef> breadcrumbs,
      required DateTime playedAt}) async {
    final uid = _userId;
    if (uid == null) return;
    try {
      await _supabase.from('recents').upsert({
        'user_id': uid,
        'app_id': _appId,
        'target_key': target.key,
        'title': title,
        'played_at': playedAt.toUtc().toIso8601String(),
        'breadcrumbs': breadcrumbs.map(breadcrumbToJson).toList(),
      });
    } catch (e) {
      logSupabaseError('_bgUpsertRecent', e);
    }
  }

  Future<void> _bgUpsertPosition(String lectureId, Duration position,
      Duration? duration, DateTime updatedAt) async {
    final uid = _userId;
    if (uid == null) return;
    try {
      await _supabase.from('playback_positions').upsert({
        'user_id': uid,
        'app_id': _appId,
        'lecture_id': lectureId,
        'position_ms': position.inMilliseconds,
        'duration_ms': duration?.inMilliseconds,
        'updated_at': updatedAt.toUtc().toIso8601String(),
      });
    } catch (e) {
      logSupabaseError('_bgUpsertPosition', e);
    }
  }

  Future<void> _bgDeletePosition(String lectureId) async {
    final uid = _userId;
    if (uid == null) return;
    try {
      await _supabase
          .from('playback_positions')
          .delete()
          .eq('user_id', uid)
          .eq('app_id', _appId)
          .eq('lecture_id', lectureId);
    } catch (e) {
      logSupabaseError('_bgDeletePosition', e);
    }
  }

  // --- UserStateDataSource implementation (delegates to local) ---

  @override
  Future<List<FavoriteItem>> getFavorites() => _local.getFavorites();

  @override
  Stream<List<FavoriteItem>> watchFavorites() => _local.watchFavorites();

  @override
  Stream<bool> watchFavorite(UserTarget target) =>
      _local.watchFavorite(target);

  @override
  Future<void> addFavorite(
    UserTarget target,
    String displayTitle, {
    List<BreadcrumbRef> breadcrumbs = const [],
  }) async {
    final savedAt = DateTime.now();
    await _local.addFavorite(target, displayTitle, breadcrumbs: breadcrumbs);
    unawaited(
      _bgUpsertFavorite(
        target,
        displayTitle,
        breadcrumbs: breadcrumbs,
        savedAt: savedAt,
      ),
    );
  }

  @override
  Future<void> removeFavorite(UserTarget target) async {
    await _local.removeFavorite(target);
    unawaited(_bgDeleteFavorite(target));
  }

  @override
  Future<bool> isFavorited(UserTarget target) => _local.isFavorited(target);

  @override
  Future<List<RecentItem>> getRecentItems() => _local.getRecentItems();

  @override
  Stream<List<RecentItem>> watchRecents() => _local.watchRecents();

  @override
  Future<void> recordRecent(
    UserTarget target,
    String displayTitle, {
    List<BreadcrumbRef> breadcrumbs = const [],
  }) async {
    final playedAt = DateTime.now();
    await _local.recordRecent(target, displayTitle, breadcrumbs: breadcrumbs);
    unawaited(
      _bgUpsertRecent(
        target,
        displayTitle,
        breadcrumbs: breadcrumbs,
        playedAt: playedAt,
      ),
    );
  }

  @override
  Future<PlaybackPositionItem?> getPlaybackPosition(String lectureId) =>
      _local.getPlaybackPosition(lectureId);

  @override
  Stream<PlaybackPositionItem?> watchPlaybackPosition(String lectureId) =>
      _local.watchPlaybackPosition(lectureId);

  @override
  Future<void> savePlaybackPosition(
    String lectureId,
    Duration position, {
    Duration? duration,
  }) async {
    final updatedAt = DateTime.now();
    await _local.savePlaybackPosition(lectureId, position, duration: duration);
    unawaited(_bgUpsertPosition(lectureId, position, duration, updatedAt));
  }

  @override
  Future<void> clearPlaybackPosition(String lectureId) async {
    await _local.clearPlaybackPosition(lectureId);
    unawaited(_bgDeletePosition(lectureId));
  }

  @override
  Future<bool> getAutoplayNext() => _local.getAutoplayNext();

  @override
  Future<void> setAutoplayNext(bool value) => _local.setAutoplayNext(value);

  @override
  Stream<bool> watchAutoplayNext() => _local.watchAutoplayNext();
}
