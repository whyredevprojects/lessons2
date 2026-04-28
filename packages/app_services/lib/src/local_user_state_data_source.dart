import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../hive/hive_registrar.g.dart';
import 'user_state_data_source.dart';

class LocalUserStateDataSource implements UserStateDataSource {
  static const _favoritesBoxName = 'favorites';
  static const _recentsBoxName = 'recents';
  static const _positionsBoxName = 'playback_positions';
  static const _preferencesBoxName = 'preferences';
  static const _autoplayNextKey = 'autoplayNext';
  static const _recentsCapacity = 30;

  late final Box<FavoriteItem> _favoritesBox;
  late final Box<RecentItem> _recentsBox;
  late final Box<PlaybackPositionItem> _positionsBox;
  late final Box<bool> _preferencesBox;

  LocalUserStateDataSource._();

  static Future<LocalUserStateDataSource> init() async {
    await Hive.initFlutter();
    // TODO(migration): users upgrading from Box<String> JSON storage will lose
    // existing favorites and recents. Add a migration step here before first
    // production release if needed.
    Hive.registerAdapters();
    return _openBoxes();
  }

  /// Alternative entry point for tests and integration-test runs.
  /// Uses [path] as the Hive storage directory instead of resolving
  /// via path_provider, preventing data leaking into the real app store.
  static bool _adaptersRegistered = false;

  static Future<LocalUserStateDataSource> initWithPath(String path) async {
    Hive.init(path);
    if (!_adaptersRegistered) {
      Hive.registerAdapters();
      _adaptersRegistered = true;
    }
    return _openBoxes();
  }

  static Future<LocalUserStateDataSource> _openBoxes() async {
    final instance = LocalUserStateDataSource._();
    instance._favoritesBox = await Hive.openBox<FavoriteItem>(
      _favoritesBoxName,
    );
    instance._recentsBox = await Hive.openBox<RecentItem>(_recentsBoxName);
    instance._positionsBox = await Hive.openBox<PlaybackPositionItem>(
      _positionsBoxName,
    );
    instance._preferencesBox = await Hive.openBox<bool>(_preferencesBoxName);
    return instance;
  }

  /// Close all Hive boxes. Call before [Hive.close] in test teardown.
  Future<void> dispose() async {
    await _favoritesBox.close();
    await _recentsBox.close();
    await _positionsBox.close();
    await _preferencesBox.close();
  }

  @visibleForTesting
  static LocalUserStateDataSource fromBoxes({
    required Box<FavoriteItem> favoritesBox,
    required Box<RecentItem> recentsBox,
    required Box<PlaybackPositionItem> positionsBox,
    required Box<bool> preferencesBox,
  }) {
    final instance = LocalUserStateDataSource._();
    instance._favoritesBox = favoritesBox;
    instance._recentsBox = recentsBox;
    instance._positionsBox = positionsBox;
    instance._preferencesBox = preferencesBox;
    return instance;
  }

  // --- Favorites ---

  @override
  Future<List<FavoriteItem>> getFavorites() async {
    return _getAllFavorites();
  }

  @override
  Stream<List<FavoriteItem>> watchFavorites() async* {
    yield _getAllFavorites();
    yield* _favoritesBox.watch().map((_) => _getAllFavorites()).distinct();
  }

  @override
  Stream<bool> watchFavorite(UserTarget target) {
    return watchFavorites()
        .map((list) => list.any((f) => f.target.key == target.key))
        .distinct();
  }

  @override
  Future<void> addFavorite(
    UserTarget target,
    String displayTitle, {
    List<BreadcrumbRef> breadcrumbs = const [],
  }) async {
    await _favoritesBox.put(
      target.key,
      FavoriteItem.of(
        target: target,
        title: displayTitle,
        savedAt: DateTime.now(),
        breadcrumbs: breadcrumbs,
      ),
    );
  }

  @override
  Future<void> removeFavorite(UserTarget target) async {
    await _favoritesBox.delete(target.key);
  }

  @override
  Future<bool> isFavorited(UserTarget target) async {
    return _favoritesBox.containsKey(target.key);
  }

  List<FavoriteItem> _getAllFavorites() {
    return _favoritesBox.values.toList()
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  }

  // --- Recents ---

  @override
  Future<List<RecentItem>> getRecentItems() async {
    return _getAllRecents();
  }

  @override
  Stream<List<RecentItem>> watchRecents() async* {
    yield _getAllRecents();
    yield* _recentsBox.watch().map((_) => _getAllRecents()).distinct();
  }

  @override
  Future<void> recordRecent(
    UserTarget target,
    String displayTitle, {
    List<BreadcrumbRef> breadcrumbs = const [],
  }) async {
    await _recentsBox.delete(target.key);
    await _recentsBox.put(
      target.key,
      RecentItem.of(
        target: target,
        title: displayTitle,
        playedAt: DateTime.now(),
        breadcrumbs: breadcrumbs,
      ),
    );
    if (_recentsBox.length > _recentsCapacity) {
      await _recentsBox.deleteAt(0);
    }
  }

  List<RecentItem> _getAllRecents() {
    return _recentsBox.values.toList()
      ..sort((a, b) => b.playedAt.compareTo(a.playedAt));
  }

  // --- Playback positions ---

  @override
  Future<PlaybackPositionItem?> getPlaybackPosition(String lectureId) async {
    return _positionsBox.get(lectureId);
  }

  @override
  Stream<PlaybackPositionItem?> watchPlaybackPosition(String lectureId) async* {
    yield _positionsBox.get(lectureId);
    yield* _positionsBox
        .watch(key: lectureId)
        .map(
          (event) =>
              event.deleted ? null : event.value as PlaybackPositionItem?,
        );
  }

  @override
  Future<void> savePlaybackPosition(
    String lectureId,
    Duration position, {
    Duration? duration,
  }) async {
    await _positionsBox.put(
      lectureId,
      PlaybackPositionItem(
        lectureId: lectureId,
        position: position,
        duration: duration,
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> clearPlaybackPosition(String lectureId) async {
    await _positionsBox.delete(lectureId);
  }

  // --- Sync helpers (used by SyncingUserStateDataSource) ---

  /// Writes [item] directly into the favorites box, preserving its original
  /// [FavoriteItem.savedAt] timestamp. Used during pull-merge on sign-in.
  Future<void> addFavoriteRaw(FavoriteItem item) async {
    await _favoritesBox.put(item.targetKey, item);
  }

  /// Bulk writes [items] directly into the favorites box.
  Future<void> addFavoritesRaw(Iterable<FavoriteItem> items) async {
    final map = {for (final item in items) item.targetKey: item};
    await _favoritesBox.putAll(map);
  }

  /// Writes [item] directly into the recents box, preserving its original
  /// [RecentItem.playedAt] timestamp. Used during pull-merge on sign-in.
  Future<void> recordRecentRaw(RecentItem item) async {
    await _recentsBox.put(item.targetKey, item);
  }

  /// Bulk writes [items] directly into the recents box.
  Future<void> recordRecentsRaw(Iterable<RecentItem> items) async {
    final map = {for (final item in items) item.targetKey: item};
    await _recentsBox.putAll(map);
  }

  /// Writes [item] directly into the positions box, preserving the original
  /// [PlaybackPositionItem.updatedAt]. Used during pull-merge on sign-in.
  Future<void> savePlaybackPositionRaw(PlaybackPositionItem item) async {
    await _positionsBox.put(item.lectureId, item);
  }

  /// Bulk writes [items] directly into the positions box.
  Future<void> savePlaybackPositionsRaw(
    Iterable<PlaybackPositionItem> items,
  ) async {
    final map = {for (final item in items) item.lectureId: item};
    await _positionsBox.putAll(map);
  }

  /// Returns all persisted playback positions. Used during push-on-sign-in.
  Future<List<PlaybackPositionItem>> getAllPlaybackPositions() async {
    return _positionsBox.values.toList();
  }

  // --- Preferences ---

  @override
  Future<bool> getAutoplayNext() async {
    return _preferencesBox.get(_autoplayNextKey, defaultValue: true) ?? true;
  }

  @override
  Future<void> setAutoplayNext(bool value) async {
    await _preferencesBox.put(_autoplayNextKey, value);
  }

  @override
  Stream<bool> watchAutoplayNext() async* {
    yield _preferencesBox.get(_autoplayNextKey, defaultValue: true) ?? true;
    yield* _preferencesBox
        .watch(key: _autoplayNextKey)
        .map((event) => event.deleted ? true : (event.value as bool? ?? true));
  }
}
