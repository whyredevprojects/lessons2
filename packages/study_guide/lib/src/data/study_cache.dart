import 'package:hive_ce/hive_ce.dart';

/// Keeps network copies of the study files between launches, by their
/// path on the site (`data/v1/study/...`).
abstract interface class StudyCache {
  String? read(String path);
  Future<void> write(String path, String body);
}

/// [StudyCache] in memory only (tests).
class MemoryStudyCache implements StudyCache {
  MemoryStudyCache([Map<String, String>? initial]) : _m = {...?initial};

  final Map<String, String> _m;

  @override
  String? read(String path) => _m[path];

  @override
  Future<void> write(String path, String body) async => _m[path] = body;
}

/// [StudyCache] in its own Hive box, `study_cache` (plain strings, no
/// adapters). Hive must already be initialised.
class HiveStudyCache implements StudyCache {
  HiveStudyCache._(this._box);

  static const boxName = 'study_cache';

  final Box<String> _box;

  /// Where the retired closed beta's copies were kept: removed on [open].
  static const _retiredPrefix = 'data/study-beta/';

  static Future<HiveStudyCache> open() async {
    final box = await Hive.openBox<String>(boxName);
    final retired = [
      for (final k in box.keys)
        if (k is String && k.startsWith(_retiredPrefix)) k,
    ];
    if (retired.isNotEmpty) await box.deleteAll(retired);
    return HiveStudyCache._(box);
  }

  @override
  String? read(String path) => _box.get(path);

  @override
  Future<void> write(String path, String body) => _box.put(path, body);
}
