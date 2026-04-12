/// A single cached entry: its fully JSON-encoded value and when it was stored.
class CacheRecord {
  /// The value serialized to a JSON string (via `jsonEncode(v.toJson())`).
  final String serialized;
  final DateTime cachedAt;

  const CacheRecord({required this.serialized, required this.cachedAt});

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
