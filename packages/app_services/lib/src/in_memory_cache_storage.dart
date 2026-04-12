import 'cache_storage.dart';

/// A [CacheStorage] backed by a plain in-memory [Map].
///
/// Entries are lost when the object is garbage-collected.  Use this when
/// short-lived session caching is sufficient and persistence across restarts
/// is not required.
class InMemoryCacheStorage implements CacheStorage {
  final Map<String, CacheRecord> _store = {};

  @override
  Future<CacheRecord?> read(String key) async => _store[key];

  @override
  Future<void> write(String key, CacheRecord record) async {
    _store[key] = record;
  }

  @override
  Future<void> delete(String key) async => _store.remove(key);

  @override
  Future<void> clear() async => _store.clear();
}
