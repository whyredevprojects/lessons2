import 'package:hive_ce/hive_ce.dart';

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
/// change shared persisted types.
final class TextSettings {
  const TextSettings({
    this.preferredSeriesId,
    this.followAlong = true,
    this.fontScale = 1.0,
    this.showSectionHeadings = true,
    this.lastRead,
  });

  /// The teacher (catalog series id) chosen in the reader; null until one is
  /// picked (the default teacher plays then).
  final String? preferredSeriesId;

  /// Highlight and scroll to the line being discussed while a class plays.
  final bool followAlong;

  /// Reader text size, relative to the theme's body text.
  final double fontScale;

  /// Show the book's section structure in the reader: numbers, labels and
  /// nesting indents (the contents page always shows it).
  final bool showSectionHeadings;

  /// The last place read, for "continue where you left off".
  final ReadingPlace? lastRead;

  TextSettings copyWith({
    String? Function()? preferredSeriesId,
    bool? followAlong,
    double? fontScale,
    bool? showSectionHeadings,
    ReadingPlace? Function()? lastRead,
  }) => TextSettings(
    preferredSeriesId: preferredSeriesId != null
        ? preferredSeriesId()
        : this.preferredSeriesId,
    followAlong: followAlong ?? this.followAlong,
    fontScale: fontScale ?? this.fontScale,
    showSectionHeadings: showSectionHeadings ?? this.showSectionHeadings,
    lastRead: lastRead != null ? lastRead() : this.lastRead,
  );
}

/// Persists [TextSettings].
abstract interface class TextSettingsStore {
  TextSettings read();
  Future<void> write(TextSettings settings);
}

class MemoryTextSettingsStore implements TextSettingsStore {
  TextSettings _s = const TextSettings();

  @override
  TextSettings read() => _s;

  @override
  Future<void> write(TextSettings settings) async => _s = settings;
}

/// [TextSettingsStore] in a Hive box of plain values (no adapters, so no
/// type ids to keep stable). Hive must already be initialised.
class HiveTextSettingsStore implements TextSettingsStore {
  HiveTextSettingsStore._(this._box);

  static const boxName = 'text_settings';

  final Box<Object> _box;

  static Future<HiveTextSettingsStore> open() async =>
      HiveTextSettingsStore._(await Hive.openBox<Object>(boxName));

  @override
  TextSettings read() {
    final chapter = _box.get('lastReadChapter') as String?;
    return TextSettings(
      preferredSeriesId: _box.get('preferredSeriesId') as String?,
      followAlong: _box.get('followAlong') as bool? ?? true,
      fontScale: (_box.get('fontScale') as num?)?.toDouble() ?? 1.0,
      showSectionHeadings: _box.get('showSectionHeadings') as bool? ?? true,
      lastRead: chapter == null
          ? null
          : ReadingPlace(chapter, _box.get('lastReadLine') as String?),
    );
  }

  @override
  Future<void> write(TextSettings s) async {
    Future<void> put(String key, Object? value) =>
        value == null ? _box.delete(key) : _box.put(key, value);
    await put('preferredSeriesId', s.preferredSeriesId);
    await put('followAlong', s.followAlong);
    await put('fontScale', s.fontScale);
    await put('showSectionHeadings', s.showSectionHeadings);
    await put('lastReadChapter', s.lastRead?.chapterKey);
    await put('lastReadLine', s.lastRead?.lineId);
  }
}
