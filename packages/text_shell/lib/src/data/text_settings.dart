import 'package:hive_ce/hive_ce.dart';

import 'reading_history.dart';

/// Where a reader left off: a chapter and (when known) a line in it.
final class ReadingPlace {
  const ReadingPlace(this.chapterKey, [this.lineId]);

  final String chapterKey;
  final String? lineId;

  @override
  bool operator ==(Object other) =>
      other is ReadingPlace &&
      other.chapterKey == chapterKey &&
      other.lineId == lineId;

  @override
  int get hashCode => Object.hash(chapterKey, lineId);
}

/// The text shell's own preferences. Kept apart from app_core's
/// `AppSettings` (a Hive type shared by every app) so text features never
/// change shared persisted types. Only the core's: an extension's own
/// preferences are `TextPref`s, stored beside these.
final class TextSettings {
  const TextSettings({
    this.preferredSeriesId,
    this.preferredTeacher,
    this.followAlong = true,
    this.fontScale = 1.0,
    this.lastRead,
  });

  /// The teacher (catalog series id) chosen in the reader; null until one is
  /// picked (the default teacher plays then).
  final String? preferredSeriesId;

  /// The teacher of [preferredSeriesId], when known: where that series has
  /// no classes on a chapter, another series of the same teacher there is
  /// chosen quietly. Null for a choice saved before series had teachers,
  /// until a chapter with that series fills it in.
  final String? preferredTeacher;

  /// Highlight and scroll to the line being discussed while a class plays.
  final bool followAlong;

  /// Reader text size, relative to the theme's body text.
  final double fontScale;

  /// The last place read, for "continue where you left off".
  final ReadingPlace? lastRead;

  TextSettings copyWith({
    String? Function()? preferredSeriesId,
    String? Function()? preferredTeacher,
    bool? followAlong,
    double? fontScale,
    ReadingPlace? Function()? lastRead,
  }) => TextSettings(
    preferredSeriesId: preferredSeriesId != null
        ? preferredSeriesId()
        : this.preferredSeriesId,
    preferredTeacher: preferredTeacher != null
        ? preferredTeacher()
        : this.preferredTeacher,
    followAlong: followAlong ?? this.followAlong,
    fontScale: fontScale ?? this.fontScale,
    lastRead: lastRead != null ? lastRead() : this.lastRead,
  );
}

/// The store keys [TextSettingsStore.read] and [TextSettingsStore.write]
/// own. A [TextPref] (an extension's own preference) never uses one.
const coreTextSettingsKeys = {
  'preferredSeriesId',
  'preferredTeacher',
  'followAlong',
  'fontScale',
  'lastReadChapter',
  'lastReadLine',
  ReadingHistory.storeKey,
};

/// Persists [TextSettings], and, beside them, the plain values of
/// extensions' own preferences ([readValue], [writeValue]), each under its
/// own key in the same store.
abstract interface class TextSettingsStore {
  TextSettings read();

  /// Writes the core settings' keys only; other keys stay as they are.
  Future<void> write(TextSettings settings);

  /// The value stored under [key], or null when none is: a bool, int,
  /// double, String or list of Strings, as [writeValue] stored it.
  Object? readValue(String key);

  /// Stores [value] under [key]; null deletes it.
  Future<void> writeValue(String key, Object? value);
}

/// A [TextSettingsStore] over flat plain values by key, the layout both
/// stores share (so a test's memory store reads like the device's box).
abstract class _KeyValueTextSettingsStore implements TextSettingsStore {
  @override
  TextSettings read() {
    final chapter = readValue('lastReadChapter') as String?;
    return TextSettings(
      preferredSeriesId: readValue('preferredSeriesId') as String?,
      preferredTeacher: readValue('preferredTeacher') as String?,
      followAlong: readValue('followAlong') as bool? ?? true,
      fontScale: (readValue('fontScale') as num?)?.toDouble() ?? 1.0,
      lastRead: chapter == null
          ? null
          : ReadingPlace(chapter, readValue('lastReadLine') as String?),
    );
  }

  /// Starts every key's write at once, so a store whose [writeValue] takes
  /// effect synchronously (memory) reads the new settings straight away.
  @override
  Future<void> write(TextSettings s) => Future.wait([
    writeValue('preferredSeriesId', s.preferredSeriesId),
    writeValue('preferredTeacher', s.preferredTeacher),
    writeValue('followAlong', s.followAlong),
    writeValue('fontScale', s.fontScale),
    writeValue('lastReadChapter', s.lastRead?.chapterKey),
    writeValue('lastReadLine', s.lastRead?.lineId),
  ]);
}

/// [TextSettingsStore] in memory (tests, and the default before an app
/// overrides it).
class MemoryTextSettingsStore extends _KeyValueTextSettingsStore {
  final _values = <String, Object>{};

  @override
  Object? readValue(String key) => _values[key];

  @override
  Future<void> writeValue(String key, Object? value) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }
}

/// [TextSettingsStore] in a Hive box of plain values (no adapters, so no
/// type ids to keep stable). Hive must already be initialised.
class HiveTextSettingsStore extends _KeyValueTextSettingsStore {
  HiveTextSettingsStore._(this._box);

  static const boxName = 'text_settings';

  final Box<Object> _box;

  static Future<HiveTextSettingsStore> open() async =>
      HiveTextSettingsStore._(await Hive.openBox<Object>(boxName));

  @override
  Object? readValue(String key) => _box.get(key);

  @override
  Future<void> writeValue(String key, Object? value) =>
      value == null ? _box.delete(key) : _box.put(key, value);
}
