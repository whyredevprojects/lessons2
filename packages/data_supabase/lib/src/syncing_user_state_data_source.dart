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

    // Trigger initial sync if already signed in (e.g. on app restart)
    final user = _supabase.auth.currentUser;
    if (user != null) {
      unawaited(_pullMergeAndPush(user.id));
    }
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
      final remoteFavKeys = await _pullFavorites(userId);
      final remoteRecentKeys = await _pullRecents(userId);
      final remotePositionIds = await _pullPositions(userId);

      await _pushLocalFavorites(userId, remoteFavKeys);
      await _pushLocalRecents(userId, remoteRecentKeys);
      await _pushLocalPositions(userId, remotePositionIds);
    } catch (e) {
      logSupabaseError('SyncingUserStateDataSource._pullMergeAndPush', e);
    }
  }

  Future<Set<String>> _pullFavorites(String userId) async {
    final rows = await _supabase
        .from('favorites')
        .select()
        .eq('user_id', userId)
        .eq('app_id', _appId);
    final items = rows.map(favoriteFromRow).toList();
    await _local.addFavoritesRaw(items);
    return items.map((i) => i.targetKey).toSet();
  }

  Future<Set<String>> _pullRecents(String userId) async {
    final rows = await _supabase
        .from('recents')
        .select()
        .eq('user_id', userId)
        .eq('app_id', _appId);
    final items = rows.map(recentFromRow).toList();
    await _local.recordRecentsRaw(items);
    return items.map((i) => i.targetKey).toSet();
  }

  Future<Set<String>> _pullPositions(String userId) async {
    final rows = await _supabase
        .from('playback_positions')
        .select()
        .eq('user_id', userId)
        .eq('app_id', _appId);
    final items = rows.map(playbackPositionFromRow).toList();
    final localPositions = await _local.getAllPlaybackPositions();
    final localMap = {for (final p in localPositions) p.lectureId: p};

    final toUpdate = <PlaybackPositionItem>[];

    for (final item in items) {
      final existing = localMap[item.lectureId];
      if (existing == null || item.updatedAt.isAfter(existing.updatedAt)) {
        toUpdate.add(item);
      }
    }

    if (toUpdate.isNotEmpty) {
      await _local.savePlaybackPositionsRaw(toUpdate);
    }
    return items.map((i) => i.lectureId).toSet();
  }

  // --- Push local-only rows after pull ---

  Future<void> _pushLocalFavorites(
    String userId,
    Set<String> remoteKeys,
  ) async {
    final localFavs = await _local.getFavorites();
    final toPush =
        localFavs
            .where((f) => !remoteKeys.contains(f.targetKey))
            .map(
              (f) => {
                'user_id': userId,
                'app_id': _appId,
                'target_key': f.targetKey,
                'title': f.title,
                'saved_at': f.savedAt.toUtc().toIso8601String(),
                'breadcrumbs': f.breadcrumbs.map(breadcrumbToJson).toList(),
              },
            )
            .toList();

    if (toPush.isNotEmpty) {
      await _supabase.from('favorites').upsert(toPush);
    }
  }

  Future<void> _pushLocalRecents(String userId, Set<String> remoteKeys) async {
    final localRecents = await _local.getRecentItems();
    final toPush =
        localRecents
            .where((r) => !remoteKeys.contains(r.targetKey))
            .map(
              (r) => {
                'user_id': userId,
                'app_id': _appId,
                'target_key': r.targetKey,
                'title': r.title,
                'played_at': r.playedAt.toUtc().toIso8601String(),
                'breadcrumbs': r.breadcrumbs.map(breadcrumbToJson).toList(),
              },
            )
            .toList();

    if (toPush.isNotEmpty) {
      await _supabase.from('recents').upsert(toPush);
    }
  }

  Future<void> _pushLocalPositions(String userId, Set<String> remoteIds) async {
    final localPositions = await _local.getAllPlaybackPositions();
    final toPush =
        localPositions
            .where((p) => !remoteIds.contains(p.lectureId))
            .map(
              (p) => {
                'user_id': userId,
                'app_id': _appId,
                'lecture_id': p.lectureId,
                'position_ms': p.position.inMilliseconds,
                'duration_ms': p.duration?.inMilliseconds,
                'updated_at': p.updatedAt.toUtc().toIso8601String(),
              },
            )
            .toList();

    if (toPush.isNotEmpty) {
      await _supabase.from('playback_positions').upsert(toPush);
    }
  }

  // --- Background upsert helpers ---

  Future<void> _bgUpsertFavorite(
    UserTarget target,
    String title, {
    required List<BreadcrumbRef> breadcrumbs,
    required DateTime savedAt,
  }) async {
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

  Future<void> _bgUpsertRecent(
    UserTarget target,
    String title, {
    required List<BreadcrumbRef> breadcrumbs,
    required DateTime playedAt,
  }) async {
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

  Future<void> _bgUpsertPosition(
    String lectureId,
    Duration position,
    Duration? duration,
    DateTime updatedAt,
  ) async {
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
  Stream<bool> watchFavorite(UserTarget target) => _local.watchFavorite(target);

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
