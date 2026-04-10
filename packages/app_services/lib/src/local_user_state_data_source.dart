import 'dart:convert';

import 'package:data_models/data_models.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import 'user_state_data_source.dart';

class LocalUserStateDataSource implements UserStateDataSource {
  static const _favoritesBoxName = 'favorites';
  static const _recentsBoxName = 'recents';
  static const _recentsCapacity = 30;

  late final Box<String> _favoritesBox;
  late final Box<String> _recentsBox;

  LocalUserStateDataSource._();

  static Future<LocalUserStateDataSource> init() async {
    await Hive.initFlutter();
    final instance = LocalUserStateDataSource._();
    instance._favoritesBox = await Hive.openBox<String>(_favoritesBoxName);
    instance._recentsBox = await Hive.openBox<String>(_recentsBoxName);
    return instance;
  }

  // --- Favorites ---

  @override
  Future<List<FavoriteItem>> getFavorites() async {
    return _getAllFavorites();
  }

  @override
  Stream<List<FavoriteItem>> watchFavorites() {
    return _favoritesBox
        .watch()
        .map((_) => _getAllFavorites())
        .distinct()
        .asBroadcastStream();
  }

  @override
  Stream<bool> watchFavorite(UserTarget target) {
    return watchFavorites()
        .map((list) => list.any((f) => f.target.key == target.key))
        .distinct();
  }

  @override
  Future<void> addFavorite(UserTarget target, String displayTitle) async {
    final json = jsonEncode({
      'target_type': _targetType(target),
      'target_id': _targetId(target),
      'title': displayTitle,
      'saved_at': DateTime.now().toIso8601String(),
    });
    await _favoritesBox.put(target.key, json);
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
    return _favoritesBox.values.map((raw) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        return FavoriteItem(
          target: _parseTarget(
            map['target_type'] as String,
            map['target_id'] as String,
          ),
          title: map['title'] as String,
          savedAt: DateTime.parse(map['saved_at'] as String),
        );
      }).toList()
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  }

  // --- Recents ---

  @override
  Future<List<RecentItem>> getRecentItems() async {
    return _getAllRecents();
  }

  @override
  Stream<List<RecentItem>> watchRecents() {
    return _recentsBox
        .watch()
        .map((_) => _getAllRecents())
        .distinct()
        .asBroadcastStream();
  }

  @override
  Future<void> recordRecent(UserTarget target, String displayTitle) async {
    // Delete then re-put to move to end
    await _recentsBox.delete(target.key);
    final json = jsonEncode({
      'target_type': _targetType(target),
      'target_id': _targetId(target),
      'title': displayTitle,
      'played_at': DateTime.now().toIso8601String(),
    });
    await _recentsBox.put(target.key, json);

    // Enforce capacity
    if (_recentsBox.length > _recentsCapacity) {
      final keysToRemove =
          _recentsBox.keys.take(_recentsBox.length - _recentsCapacity).toList();
      for (final key in keysToRemove) {
        await _recentsBox.delete(key);
      }
    }
  }

  List<RecentItem> _getAllRecents() {
    return _recentsBox.values.map((raw) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        return RecentItem(
          target: _parseTarget(
            map['target_type'] as String,
            map['target_id'] as String,
          ),
          title: map['title'] as String,
          playedAt: DateTime.parse(map['played_at'] as String),
        );
      }).toList()
      ..sort((a, b) => b.playedAt.compareTo(a.playedAt));
  }

  // --- Helpers ---

  static String _targetType(UserTarget target) => switch (target) {
    LectureUserTarget() => 'lecture',
    SeriesUserTarget() => 'series',
    NavigationTagUserTarget() => 'navigationTag',
    MetaTagUserTarget() => 'metaTag',
  };

  static String _targetId(UserTarget target) => switch (target) {
    LectureUserTarget(:final id) => id,
    SeriesUserTarget(:final id) => id,
    NavigationTagUserTarget(:final id) => id,
    MetaTagUserTarget(:final id) => id,
  };

  static UserTarget _parseTarget(String type, String id) => switch (type) {
    'lecture' => UserTarget.lecture(id),
    'series' => UserTarget.series(id),
    'navigationTag' => UserTarget.navigationTag(id),
    'metaTag' => UserTarget.metaTag(id),
    _ => throw ArgumentError('Unknown target type: $type'),
  };
}
