import 'dart:convert';

import 'package:hive_ce/hive_ce.dart';

import 'cache_storage.dart';

/// A [CacheStorage] backed by a Hive CE [Box<String>].
///
/// Each entry is serialized as a JSON string containing the value and the
/// cached-at timestamp, so data survives app restarts.
///
/// [value] written to this storage must be a JSON-encodable Dart type
/// (Map, List, String, num, or bool) — i.e. the result of calling `.toJson()`
/// on your model objects before passing them to [CachingContentDataSource].
///
/// Example — open a box and hand it to the storage:
/// ```dart
/// final box = await Hive.openBox<String>('content_cache');
/// final storage = HiveCacheStorage(box);
/// ```
class HiveCacheStorage implements CacheStorage {
  final Box<String> _box;

  HiveCacheStorage(this._box);

  @override
  Future<CacheRecord?> read(String key) async {
    final raw = _box.get(key);
    if (raw == null) return null;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return CacheRecord(
      value: map['v'] as Object,
      cachedAt: DateTime.parse(map['at'] as String),
    );
  }

  @override
  Future<void> write(String key, CacheRecord record) async {
    final encoded = jsonEncode({
      'v': record.value,
      'at': record.cachedAt.toIso8601String(),
    });
    await _box.put(key, encoded);
  }

  @override
  Future<void> delete(String key) => _box.delete(key);

  @override
  Future<void> clear() => _box.clear();
}
