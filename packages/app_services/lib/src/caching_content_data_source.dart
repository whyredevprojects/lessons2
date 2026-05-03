import 'dart:convert';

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

  const CacheOptions({required this.expiration, this.refreshWithStale = false});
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
  }) : _storage = storage,
       _now = clock ?? DateTime.now;

  // ---------------------------------------------------------------------------
  // Core caching logic
  // ---------------------------------------------------------------------------

  /// [encode] converts a value to a JSON string for storage.
  /// [decode] reconstructs a value from a stored JSON string.
  Future<T> _cached<T>(
    String key,
    Future<T> Function() fetch,
    String Function(T) encode,
    T Function(String) decode,
  ) async {
    final now = _now();
    final record = await _storage.read(key);

    if (record != null && !record.isExpired(options.expiration, now)) {
      return decode(record.serialized);
    }

    if (record != null && options.refreshWithStale) {
      // Return stale value immediately; refresh in the background.
      _refresh(key, fetch, encode).ignore();
      return decode(record.serialized);
    }

    final value = await fetch();
    await _storage.write(
      key,
      CacheRecord(serialized: encode(value), cachedAt: now),
    );
    return value;
  }

  Future<void> _refresh<T>(
    String key,
    Future<T> Function() fetch,
    String Function(T) encode,
  ) async {
    final value = await fetch();
    await _storage.write(
      key,
      CacheRecord(serialized: encode(value), cachedAt: _now()),
    );
  }

  // ---------------------------------------------------------------------------
  // Cache management
  // ---------------------------------------------------------------------------

  /// Removes all cached entries.
  Future<void> clearCache() => _storage.clear();

  /// Removes the cached entry for [key].
  Future<void> invalidate(String key) => _storage.delete(key);

  // ---------------------------------------------------------------------------
  // ContentDataSource — each method owns its encode/decode pair
  // ---------------------------------------------------------------------------

  @override
  Future<HomeData> getHomeData() => _cached(
    'getHomeData',
    _delegate.getHomeData,
    (v) => jsonEncode(v.toJson()),
    (s) => HomeData.fromJson(jsonDecode(s) as Map<String, dynamic>),
  );

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) => _cached(
    'getChildren:${target.key}',
    () => _delegate.getChildren(target),
    (v) => jsonEncode(v.map((e) => e.toJson()).toList()),
    (s) => (jsonDecode(s) as List)
        .map((e) => NavigationChild.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  @override
  Future<List<NavigationCrumb>> resolveTags(List<UserTarget> targets) =>
      _cached(
        'resolveTags:${targets.map((t) => t.key).join(',')}',
        () => _delegate.resolveTags(targets),
        (v) => jsonEncode(v.map((e) => e.toJson()).toList()),
        (s) => (jsonDecode(s) as List)
            .map((e) => NavigationCrumb.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  @override
  Future<Lecture> getLecture(String lectureId) => _cached(
    'getLecture:$lectureId',
    () => _delegate.getLecture(lectureId),
    (v) => jsonEncode(v.toJson()),
    (s) => Lecture.fromJson(jsonDecode(s) as Map<String, dynamic>),
  );

  @override
  Future<Series> getSeries(String seriesId) => _cached(
    'getSeries:$seriesId',
    () => _delegate.getSeries(seriesId),
    (v) => jsonEncode(v.toJson()),
    (s) => Series.fromJson(jsonDecode(s) as Map<String, dynamic>),
  );

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) => _cached(
    'getSeriesLectures:$seriesId',
    () => _delegate.getSeriesLectures(seriesId),
    (v) => jsonEncode(v.map((e) => e.toJson()).toList()),
    (s) => (jsonDecode(s) as List)
        .map((e) => Lecture.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  @override
  Future<NavigationTag> getNavigationTag(String id) => _cached(
    'getNavigationTag:$id',
    () => _delegate.getNavigationTag(id),
    (v) => jsonEncode(v.toJson()),
    (s) => NavigationTag.fromJson(jsonDecode(s) as Map<String, dynamic>),
  );

  @override
  Future<MetaTag> getMetaTag(String id) => _cached(
    'getMetaTag:$id',
    () => _delegate.getMetaTag(id),
    (v) => jsonEncode(v.toJson()),
    (s) => MetaTag.fromJson(jsonDecode(s) as Map<String, dynamic>),
  );
}
