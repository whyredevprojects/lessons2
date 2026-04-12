import 'package:data_models/data_models.dart';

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

class _CacheEntry {
  final Object? value;
  final DateTime cachedAt;

  _CacheEntry(this.value, this.cachedAt);

  bool isExpired(Duration expiration, DateTime now) =>
      now.difference(cachedAt) > expiration;
}

/// A [ContentDataSource] decorator that caches results in memory.
///
/// Wrap any [ContentDataSource] to avoid redundant fetches:
///
/// ```dart
/// CachingContentDataSource(
///   remoteSource,
///   options: const CacheOptions(
///     expiration: Duration(minutes: 5),
///     refreshWithStale: true,
///   ),
/// )
/// ```
///
/// With [CacheOptions.refreshWithStale] enabled, stale entries are returned
/// immediately and the cache is refreshed in the background so callers
/// never block on a network round-trip after the first successful fetch.
class CachingContentDataSource implements ContentDataSource {
  final ContentDataSource _delegate;
  final CacheOptions options;
  final DateTime Function() _now;

  final Map<String, _CacheEntry> _cache = {};

  CachingContentDataSource(
    this._delegate, {
    required this.options,
    // Overridable for testing.
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  Future<T> _cached<T>(String key, Future<T> Function() fetch) async {
    final now = _now();
    final entry = _cache[key];

    if (entry != null && !entry.isExpired(options.expiration, now)) {
      return entry.value as T;
    }

    if (entry != null && options.refreshWithStale) {
      // Return the stale value immediately and refresh in the background.
      _refresh(key, fetch).ignore();
      return entry.value as T;
    }

    final value = await fetch();
    _cache[key] = _CacheEntry(value, now);
    return value;
  }

  Future<void> _refresh(String key, Future<Object?> Function() fetch) async {
    final value = await fetch();
    _cache[key] = _CacheEntry(value, _now());
  }

  /// Removes all cached entries.
  void clearCache() => _cache.clear();

  /// Removes the cached entry for [key].
  void invalidate(String key) => _cache.remove(key);

  @override
  Future<HomeData> getHomeData() =>
      _cached('getHomeData', _delegate.getHomeData);

  @override
  Future<List<NavigationChild>> getChildren(String tagId) =>
      _cached('getChildren:$tagId', () => _delegate.getChildren(tagId));

  @override
  Future<List<NavigationCrumb>> resolveTags(List<String> tagIds) => _cached(
      'resolveTags:${tagIds.join(',')}', () => _delegate.resolveTags(tagIds));

  @override
  Future<Lecture> getLecture(String lectureId) =>
      _cached('getLecture:$lectureId', () => _delegate.getLecture(lectureId));

  @override
  Future<Series> getSeries(String seriesId) =>
      _cached('getSeries:$seriesId', () => _delegate.getSeries(seriesId));

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) =>
      _cached('getSeriesLectures:$seriesId',
          () => _delegate.getSeriesLectures(seriesId));
}
