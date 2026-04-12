import 'package:data_models/data_models.dart';

import 'cache_storage.dart';

export 'cache_storage.dart';
export 'hive_cache_storage.dart';
export 'in_memory_cache_storage.dart';

/// Options for configuring cache behavior.
class CacheOptions {
  /// How long a cached result remains valid.
  final Duration expiration;

  /// When true, a stale cached value is returned immediately while a
  /// background fetch refreshes the cache (stale-while-revalidate pattern).
  final bool refreshWithStale;

  const CacheOptions({
    required this.expiration,
    this.refreshWithStale = false,
  });
}

/// A [ContentDataSource] decorator that caches results via a [CacheStorage].
///
/// ```dart
/// CachingContentDataSource(
///   remoteSource,
///   storage: InMemoryCacheStorage(),
///   options: const CacheOptions(
///     expiration: Duration(minutes: 5),
///     refreshWithStale: true,
///   ),
/// )
/// ```
///
/// Swap in [HiveCacheStorage] to persist the cache across app restarts:
/// ```dart
/// final box = await Hive.openBox<String>('content_cache');
/// CachingContentDataSource(
///   remoteSource,
///   storage: HiveCacheStorage(box),
///   options: const CacheOptions(expiration: Duration(hours: 1)),
/// )
/// ```
///
/// Values passed to storage are always JSON-compatible (Map, List, or
/// primitive), so any [CacheStorage] backend can safely serialize them.
class CachingContentDataSource implements ContentDataSource {
  final ContentDataSource _delegate;
  final CacheStorage _storage;
  final CacheOptions options;
  final DateTime Function() _now;

  CachingContentDataSource(
    this._delegate, {
    required CacheStorage storage,
    required this.options,
    // Overridable for testing.
    DateTime Function()? clock,
  })  : _storage = storage,
        _now = clock ?? DateTime.now;

  // ---------------------------------------------------------------------------
  // Core caching logic
  // ---------------------------------------------------------------------------

  Future<T> _cached<T>(
    String key,
    Future<T> Function() fetch,
    Object Function(T) encode,
    T Function(Object) decode,
  ) async {
    final now = _now();
    final record = await _storage.read(key);

    if (record != null && !record.isExpired(options.expiration, now)) {
      return decode(record.value);
    }

    if (record != null && options.refreshWithStale) {
      // Return stale value immediately; refresh in the background.
      _refresh(key, fetch, encode).ignore();
      return decode(record.value);
    }

    final value = await fetch();
    await _storage.write(key, CacheRecord(value: encode(value), cachedAt: now));
    return value;
  }

  Future<void> _refresh<T>(
    String key,
    Future<T> Function() fetch,
    Object Function(T) encode,
  ) async {
    final value = await fetch();
    await _storage.write(
        key, CacheRecord(value: encode(value), cachedAt: _now()));
  }

  // ---------------------------------------------------------------------------
  // Cache management
  // ---------------------------------------------------------------------------

  /// Removes all cached entries.
  Future<void> clearCache() => _storage.clear();

  /// Removes the cached entry for [key].
  Future<void> invalidate(String key) => _storage.delete(key);

  // ---------------------------------------------------------------------------
  // ContentDataSource — each method supplies its own encode/decode pair
  // ---------------------------------------------------------------------------

  @override
  Future<HomeData> getHomeData() => _cached(
        'getHomeData',
        _delegate.getHomeData,
        (v) => v.toJson(),
        (raw) => HomeData.fromJson(raw as Map<String, dynamic>),
      );

  @override
  Future<List<NavigationChild>> getChildren(String tagId) => _cached(
        'getChildren:$tagId',
        () => _delegate.getChildren(tagId),
        (v) => v.map(_encodeNavigationChild).toList(),
        (raw) => (raw as List).map(_decodeNavigationChild).toList(),
      );

  @override
  Future<List<NavigationCrumb>> resolveTags(List<String> tagIds) => _cached(
        'resolveTags:${tagIds.join(',')}',
        () => _delegate.resolveTags(tagIds),
        (v) => v.map(_encodeNavigationCrumb).toList(),
        (raw) => (raw as List).map(_decodeNavigationCrumb).toList(),
      );

  @override
  Future<Lecture> getLecture(String lectureId) => _cached(
        'getLecture:$lectureId',
        () => _delegate.getLecture(lectureId),
        (v) => v.toJson(),
        (raw) => Lecture.fromJson(raw as Map<String, dynamic>),
      );

  @override
  Future<Series> getSeries(String seriesId) => _cached(
        'getSeries:$seriesId',
        () => _delegate.getSeries(seriesId),
        (v) => v.toJson(),
        (raw) => Series.fromJson(raw as Map<String, dynamic>),
      );

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) => _cached(
        'getSeriesLectures:$seriesId',
        () => _delegate.getSeriesLectures(seriesId),
        (v) => v.map((e) => e.toJson()).toList(),
        (raw) =>
            (raw as List).map((e) => Lecture.fromJson(e as Map<String, dynamic>)).toList(),
      );

  // ---------------------------------------------------------------------------
  // Manual serialization for types without JSON codegen
  // (NavigationChild and NavigationCrumb have no .g.dart)
  // ---------------------------------------------------------------------------

  static Map<String, dynamic> _encodeNavigationChild(NavigationChild child) =>
      switch (child) {
        SubTagChild(:final tag) => {'type': 'subTag', 'tag': tag.toJson()},
        LectureChild(:final lecture) => {
            'type': 'lecture',
            'lecture': lecture.toJson()
          },
        SeriesChild(:final series) => {
            'type': 'series',
            'series': series.toJson()
          },
      };

  static NavigationChild _decodeNavigationChild(Object raw) {
    final map = raw as Map<String, dynamic>;
    return switch (map['type'] as String) {
      'subTag' => NavigationChild.subTag(
          NavigationTag.fromJson(map['tag'] as Map<String, dynamic>)),
      'lecture' => NavigationChild.lecture(
          Lecture.fromJson(map['lecture'] as Map<String, dynamic>)),
      'series' => NavigationChild.series(
          Series.fromJson(map['series'] as Map<String, dynamic>)),
      final t => throw ArgumentError('Unknown NavigationChild type: $t'),
    };
  }

  static Map<String, dynamic> _encodeNavigationCrumb(NavigationCrumb crumb) =>
      {
        'title': crumb.title,
        'target': _encodeNavigationChild(crumb.target),
      };

  static NavigationCrumb _decodeNavigationCrumb(Object raw) {
    final map = raw as Map<String, dynamic>;
    return NavigationCrumb(
      title: map['title'] as String,
      target: _decodeNavigationChild(map['target']!),
    );
  }
}
