import 'package:emunas_data/emunas_data.dart';
import 'package:l10n/l10n.dart';

/// The part of the Tanya the series learn, Likkutei Amarim: its foreword,
/// then its chapters.
///
/// A chapter's key is in links and saved on devices, so it never changes.
abstract final class TanyaChapters {
  static const foreword = 'foreword';
  static const count = 53;

  static String key(int chapter) => 'chapter-$chapter';

  static final List<String> keys = List.unmodifiable([
    foreword,
    for (var i = 1; i <= count; i++) key(i),
  ]);

  /// The chapter number in [key]; null for the foreword and anything else.
  static int? number(String key) {
    final i = keys.indexOf(key);
    return i < 1 ? null : i;
  }

  /// What stands for the chapter in the contents: its number.
  static String mark(String key) => number(key)?.toString() ?? 'הק׳';

  static String name(String key, AppLocalizations words) =>
      switch (number(key)) {
        final n? => words.pick(en: 'Tanya, Perek $n', he: 'תניא, פרק $n'),
        null => words.pick(en: 'Tanya, Hakdamah', he: 'תניא, הקדמה'),
      };
}

/// The catalog's series that learn the Tanya, with the area each is in.
Iterable<({EmunasArea area, EmunasGroup series})> tanyaSeries(
  EmunasCatalog catalog,
) sync* {
  Iterable<EmunasGroup> under(Iterable<EmunasItem> items) sync* {
    for (final group in items.whereType<EmunasGroup>()) {
      if (_series.contains(group.id)) yield group;
      yield* under(group.items);
    }
  }

  for (final area in catalog.areas) {
    for (final series in under(area.items)) {
      yield (area: area, series: series);
    }
  }
}

const _series = {'tanya-en', 'tanya-yi'};

/// The chapter each class of the Tanya series opens, by class id: the first
/// one the catalog names for it ("א-ב" opens chapter 1), but for [_heard].
Map<String, String> tanyaChapters(EmunasCatalog catalog) {
  final out = <String, String>{};
  for (final (area: _, :series) in tanyaSeries(catalog)) {
    for (final c in series.classes) {
      final key =
          _heard[c.id] ?? (c.perek == null ? null : tanyaChapterKey(c.perek!));
      if (key != null) out[c.id] = key;
    }
  }
  return out;
}

/// The classes whose chapter the catalog doesn't name, or names wrongly, by
/// the one they start in. Their notes and a match of the recording's
/// transcript to the text agree on it (for the last, the notes alone).
final _heard = {
  // The catalog names another.
  'en-tanya-en-33': TanyaChapters.key(15),
  'en-tanya-en-35': TanyaChapters.key(16),
  // It opens with the first words of chapter 19.
  'en-tanya-en-39': TanyaChapters.key(19),
  'yi-tanya-1-10': TanyaChapters.key(3),
  'yi-tanya-1-15': TanyaChapters.key(4),
  'yi-tanya-1-25': TanyaChapters.key(10),
  'yi-tanya-1-26': TanyaChapters.key(9),
  'yi-tanya-1-31': TanyaChapters.key(15),
  'yi-tanya-1-32': TanyaChapters.key(14),
  'yi-tanya-1-37': TanyaChapters.key(18),
  // It names none.
  'en-tanya-en-10': TanyaChapters.key(4),
  'en-tanya-en-29': TanyaChapters.key(13),
  'en-tanya-en-30': TanyaChapters.key(13),
  'en-tanya-en-37': TanyaChapters.key(18),
  'en-tanya-en-38': TanyaChapters.key(18),
  'en-tanya-en-40': TanyaChapters.key(25),
  'en-tanya-en-unc-43': TanyaChapters.key(26),
};

/// The first chapter the catalog's [perek] names, such as `ב`, `ו-ז`,
/// `י"ז וי"ח` or `הקדמה`; null when it names none.
String? tanyaChapterKey(String perek) {
  final first = perek.trim().split(RegExp(r'[\s\-־–]+')).first;
  if (first == 'הקדמה') return TanyaChapters.foreword;
  final letters = first.replaceAll(RegExp('["\'”“״׳]'), '');
  var number = 0;
  for (final letter in letters.split('')) {
    final value = _values[letter];
    if (value == null) return null;
    number += value;
  }
  return number < 1 || number > TanyaChapters.count
      ? null
      : TanyaChapters.key(number);
}

const _values = {
  'א': 1, 'ב': 2, 'ג': 3, 'ד': 4, 'ה': 5, 'ו': 6, 'ז': 7, 'ח': 8, 'ט': 9, //
  'י': 10, 'כ': 20, 'ל': 30, 'מ': 40, 'נ': 50,
};
