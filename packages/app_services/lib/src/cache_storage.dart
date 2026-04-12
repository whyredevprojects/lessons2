/// A single cached entry: its serialized value and when it was stored.
///
/// [value] must be a JSON-compatible Dart type (Map, List, String, num, or
/// bool) so that persistent backends can round-trip it through JSON encoding.
class CacheRecord {
  final Object value;
  final DateTime cachedAt;

  const CacheRecord({required this.value, required this.cachedAt});

  bool isExpired(Duration expiration, DateTime now) =>
      now.difference(cachedAt) > expiration;
}

/// Storage backend contract for [CachingContentDataSource].
///
/// Implementations are responsible for persisting and retrieving
/// [CacheRecord]s keyed by arbitrary strings.
abstract interface class CacheStorage {
  Future<CacheRecord?> read(String key);
  Future<void> write(String key, CacheRecord record);
  Future<void> delete(String key);
  Future<void> clear();
}
