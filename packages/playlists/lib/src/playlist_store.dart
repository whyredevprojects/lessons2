import 'dart:convert';

import 'package:app_services/app_services.dart' show openWholeBox;
import 'package:hive_ce/hive_ce.dart';

/// What this device keeps of playlists: the playlists themselves are with the
/// account.
abstract interface class PlaylistStore {
  /// The parts heard ([PlaylistPart.key]), the last one last.
  List<String> get heard;
  Future<void> saveHeard(List<String> keys);

  /// By playlist, the part the listener is up to; the number of its parts
  /// when it was heard to the end.
  Map<int, int> get places;
  Future<void> savePlaces(Map<int, int> places);

  /// The languages last asked for; null before a choice.
  List<String>? get languages;
  Future<void> saveLanguages(List<String> codes);
}

/// In memory: tests, and the default before an app overrides it.
class MemoryPlaylistStore implements PlaylistStore {
  @override
  List<String> heard = [];
  @override
  Map<int, int> places = {};
  @override
  List<String>? languages;

  @override
  Future<void> saveHeard(List<String> keys) async => heard = keys;
  @override
  Future<void> savePlaces(Map<int, int> places) async => this.places = places;
  @override
  Future<void> saveLanguages(List<String> codes) async => languages = codes;
}

/// In a Hive box of JSON. Hive must already be initialised.
class HivePlaylistStore implements PlaylistStore {
  HivePlaylistStore._(this._box);

  // On users' devices: never rename any of them.
  static const _boxName = 'playlists';
  static const _heard = 'heard';
  static const _places = 'places';
  static const _languages = 'languages';

  final Box<String> _box;

  static Future<HivePlaylistStore> open() async =>
      HivePlaylistStore._((await openWholeBox<String>(_boxName)).box);

  Object? _read(String key) {
    final value = _box.get(key);
    return value == null ? null : jsonDecode(value);
  }

  @override
  List<String> get heard => (_read(_heard) as List?)?.cast() ?? const [];
  @override
  Future<void> saveHeard(List<String> keys) =>
      _box.put(_heard, jsonEncode(keys));

  @override
  Map<int, int> get places => {
    for (final e in (_read(_places) as Map? ?? const {}).entries)
      int.parse(e.key as String): e.value as int,
  };
  @override
  Future<void> savePlaces(Map<int, int> places) => _box.put(
    _places,
    jsonEncode({for (final e in places.entries) '${e.key}': e.value}),
  );

  @override
  List<String>? get languages => (_read(_languages) as List?)?.cast();
  @override
  Future<void> saveLanguages(List<String> codes) =>
      _box.put(_languages, jsonEncode(codes));
}
