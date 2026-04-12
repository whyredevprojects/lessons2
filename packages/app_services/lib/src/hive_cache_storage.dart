import 'dart:convert';

import 'package:hive_ce/hive_ce.dart';

import 'cache_storage.dart';

/// A [CacheStorage] backed by a Hive CE [Box<String>].
///
/// Each entry is persisted as a JSON string so data survives app restarts.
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
      serialized: map['s'] as String,
      cachedAt: DateTime.parse(map['at'] as String),
    );
  }

  @override
  Future<void> write(String key, CacheRecord record) async {
    final encoded = jsonEncode({
      's': record.serialized,
      'at': record.cachedAt.toIso8601String(),
    });
    await _box.put(key, encoded);
  }

  @override
  Future<void> delete(String key) => _box.delete(key);

  @override
  Future<void> clear() => _box.clear();
}
