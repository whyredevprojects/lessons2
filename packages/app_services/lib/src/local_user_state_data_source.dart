import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../hive/hive_registrar.g.dart';
import 'user_state_data_source.dart';

class LocalUserStateDataSource implements UserStateDataSource {
  static const _favoritesBoxName = 'favorites_v2';
  static const _recentsBoxName = 'recents_v2';
  static const _positionsBoxName = 'playback_positions';
  static const _appSettingsBoxName = 'app_settings';
  static const _appSettingsKey = 'current';
  static const _completionsBoxName = 'completions';

  /// Enough that a part of the catalog left for a while still has its own
  /// recents among them.
  static const _recentsCapacity = 200;

  late final Box<FavoriteItem> _favoritesBox;
  late final Box<RecentItem> _recentsBox;
  late final Box<PlaybackPositionItem> _positionsBox;
  late final Box<AppSettings> _appSettingsBox;
  late final Box<CompletionItem> _completionsBox;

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
    instance._favoritesBox = await _openBox<FavoriteItem>(_favoritesBoxName);
    instance._recentsBox = await _openBox<RecentItem>(_recentsBoxName);
    instance._positionsBox = await _openBox<PlaybackPositionItem>(
      _positionsBoxName,
    );
    instance._appSettingsBox = await _openBox<AppSettings>(_appSettingsBoxName);
    instance._completionsBox = await _openBox<CompletionItem>(
      _completionsBoxName,
    );
    return instance;
  }

  /// Opens [name], deleting and recreating it if its stored records can't be
  /// read (e.g. written under an incompatible schema). A plain [Box] decodes
  /// every record on open, so one bad record would otherwise stop the app from
  /// starting; losing that box's local state is the lesser harm.
  static Future<Box<T>> _openBox<T>(String name) async {
    try {
      return await Hive.openBox<T>(name);
    } catch (e, st) {
      debugPrint('Hive box "$name" is unreadable; resetting it. $e\n$st');
      // openBox closes the failed box without awaiting it; on IO that close
      // races this delete for the lock file, so retry once.
      await Hive.deleteBoxFromDisk(name)
          .catchError((Object _) => Hive.deleteBoxFromDisk(name));
      return Hive.openBox<T>(name);
    }
  }

  /// Close all Hive boxes. Call before [Hive.close] in test teardown.
  Future<void> dispose() async {
    await _favoritesBox.close();
    await _recentsBox.close();
    await _positionsBox.close();
    await _appSettingsBox.close();
    await _completionsBox.close();
  }

  @visibleForTesting
  static LocalUserStateDataSource fromBoxes({
    required Box<FavoriteItem> favoritesBox,
    required Box<RecentItem> recentsBox,
    required Box<PlaybackPositionItem> positionsBox,
    required Box<AppSettings> appSettingsBox,
    required Box<CompletionItem> completionsBox,
  }) {
    final instance = LocalUserStateDataSource._();
    instance._favoritesBox = favoritesBox;
    instance._recentsBox = recentsBox;
    instance._positionsBox = positionsBox;
    instance._appSettingsBox = appSettingsBox;
    instance._completionsBox = completionsBox;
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
  Future<void> addFavorite(UserTarget target, String displayTitle) async {
    await _favoritesBox.put(
      target.key,
      FavoriteItem.of(
        target: target,
        title: displayTitle,
        savedAt: DateTime.now(),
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
  Stream<bool> watchRecent(UserTarget target) {
    return watchRecents()
        .map((list) => list.any((r) => r.target.key == target.key))
        .distinct();
  }

  @override
  Future<void> recordRecent(UserTarget target, String displayTitle) async {
    await _recentsBox.put(
      target.key,
      RecentItem.of(
        target: target,
        title: displayTitle,
        playedAt: DateTime.now(),
      ),
    );
    if (_recentsBox.length > _recentsCapacity) {
      // By time: the box orders its records by key.
      await _recentsBox.delete(_getAllRecents().last.targetKey);
    }
  }

  @override
  Future<void> removeRecent(UserTarget target) async {
    await _recentsBox.delete(target.key);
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
    required Duration duration,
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

  // --- App Settings ---

  @override
  AppSettings get appSettings =>
      _appSettingsBox.get(_appSettingsKey) ?? const AppSettings();

  @override
  Future<void> updateAppSettings(AppSettings settings) =>
      _appSettingsBox.put(_appSettingsKey, settings);

  @override
  Stream<AppSettings> watchAppSettings() async* {
    yield appSettings;
    yield* _appSettingsBox.watch(key: _appSettingsKey).map((_) => appSettings);
  }

  // --- Completions ---

  @override
  Future<void> markCompleted(
    String lectureId, {
    required int durationSeconds,
    DateTime? at,
  }) async {
    if (_completionsBox.containsKey(lectureId)) return;
    await _completionsBox.put(
      lectureId,
      CompletionItem(
        lectureId: lectureId,
        completedAt: at ?? DateTime.now(),
        durationSeconds: durationSeconds,
      ),
    );
  }

  @override
  Future<void> markUncompleted(String lectureId) =>
      _completionsBox.delete(lectureId);

  @override
  Future<bool> isCompleted(String lectureId) async =>
      _completionsBox.containsKey(lectureId);

  @override
  Stream<bool> watchCompleted(String lectureId) async* {
    yield _completionsBox.containsKey(lectureId);
    yield* _completionsBox
        .watch(key: lectureId)
        .map((_) => _completionsBox.containsKey(lectureId))
        .distinct();
  }

  @override
  Future<List<CompletionItem>> getCompletions() async =>
      _completionsBox.values.toList();

  @override
  Stream<List<CompletionItem>> watchCompletions() async* {
    yield _completionsBox.values.toList();
    yield* _completionsBox
        .watch()
        .map((_) => _completionsBox.values.toList())
        .distinct(
          (a, b) =>
              a.length == b.length &&
              a.map((e) => e.lectureId).toSet() ==
                  b.map((e) => e.lectureId).toSet(),
        );
  }

  @override
  Future<void> resetCompletions(List<String> lectureIds) =>
      _completionsBox.deleteAll(lectureIds);
}
