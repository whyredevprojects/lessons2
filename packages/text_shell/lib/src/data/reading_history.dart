import 'dart:convert';

import 'text_settings.dart';

/// A chapter read, and where in it the reader left off.
final class ReadChapter {
  const ReadChapter(this.place, {this.at});

  final ReadingPlace place;

  /// When it was last read; null for a place saved without a time.
  final DateTime? at;
}

/// The chapters read, the latest first, each once.
///
/// Kept under a key of its own in the [TextSettingsStore], not in
/// [TextSettings], so that changing a setting doesn't write it again.
abstract final class ReadingHistory {
  /// The key it is stored under.
  static const storeKey = 'recentlyRead';

  /// Enough that a book left for a while still has its place among them.
  static const capacity = 100;

  /// What [store] has; before there was a history, the last place read.
  static List<ReadChapter> read(TextSettingsStore store) {
    final stored = store.readValue(storeKey);
    if (stored is! List) {
      final last = store.read().lastRead;
      return [if (last != null) ReadChapter(last)];
    }
    return [for (final entry in stored) ?_decode(entry)];
  }

  static Future<void> write(
    TextSettingsStore store,
    List<ReadChapter> history,
  ) => store.writeValue(storeKey, [
    for (final ReadChapter(:place, :at) in history)
      jsonEncode([place.chapterKey, place.lineId, at?.millisecondsSinceEpoch]),
  ]);

  /// [history] with [chapter] as the latest.
  static List<ReadChapter> add(
    List<ReadChapter> history,
    ReadChapter chapter,
  ) => [
    chapter,
    ...history
        .where((r) => r.place.chapterKey != chapter.place.chapterKey)
        .take(capacity - 1),
  ];

  /// Null for an entry that can't be read: one is not worth losing the rest.
  static ReadChapter? _decode(Object? entry) {
    if (entry is! String) return null;
    try {
      return switch (jsonDecode(entry)) {
        [final String key, final String? line, final int? at] => ReadChapter(
          ReadingPlace(key, line),
          at: at == null ? null : DateTime.fromMillisecondsSinceEpoch(at),
        ),
        _ => null,
      };
    } on FormatException {
      return null;
    }
  }
}
