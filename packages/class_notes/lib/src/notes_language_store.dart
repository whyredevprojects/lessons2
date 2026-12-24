import 'package:hive_ce/hive_ce.dart';

/// Remembers the language the listener reads notes in: a choice for each
/// default language, so picking Hebrew on a Yiddish class is kept for the
/// Yiddish classes and leaves the English ones alone.
abstract interface class NotesLanguageStore {
  /// The code picked for classes whose notes open in [defaultLanguage].
  String? read(String defaultLanguage);
  Future<void> write(String defaultLanguage, String code);
}

/// [NotesLanguageStore] in memory only: forgotten when the app closes.
class MemoryNotesLanguageStore implements NotesLanguageStore {
  final _codes = <String, String>{};

  @override
  String? read(String defaultLanguage) => _codes[defaultLanguage];

  @override
  Future<void> write(String defaultLanguage, String code) async =>
      _codes[defaultLanguage] = code;
}

/// [NotesLanguageStore] in its own Hive box (plain strings, no adapters; on
/// users' devices, never rename it). Hive must already be initialised.
class HiveNotesLanguageStore implements NotesLanguageStore {
  HiveNotesLanguageStore._(this._box);

  static const boxName = 'class_notes_language';

  final Box<String> _box;

  static Future<HiveNotesLanguageStore> open() async =>
      HiveNotesLanguageStore._(await Hive.openBox<String>(boxName));

  @override
  String? read(String defaultLanguage) => _box.get(defaultLanguage);

  @override
  Future<void> write(String defaultLanguage, String code) =>
      _box.put(defaultLanguage, code);
}
