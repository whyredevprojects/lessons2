import 'package:emunas_data/emunas_data.dart';

import 'bidi.dart';
import 'hebrew_year.dart';

/// The words shown for each class.
///
/// Many catalog titles repeat ("Bris Milah", "Purim Seudah"), and favorites,
/// recents and the player show a title with nothing around it. So a repeated
/// title carries its year, or its catalog number where the year doesn't
/// settle it. What the title doesn't say goes in the subtitle.
class ClassLabels {
  ClassLabels(EmunasCatalog catalog) {
    // The parts of one shiur share its title, so it counts once.
    final shiurim = {for (final c in catalog.classes) c.shiurId: c}.values;
    for (final c in shiurim) {
      _count(c.title);
      if (c.years.isNotEmpty) _count(_dated(c));
    }
  }

  final _uses = <String, int>{};

  void _count(String title) =>
      _uses.update(title, (n) => n + 1, ifAbsent: () => 1);

  bool _repeats(String title) => (_uses[title] ?? 0) > 1;

  static String _dated(EmunasClass c) => '${c.title}\n${c.years.join(',')}';

  /// The title of the whole shiur [c] is, or is a part of.
  String shiurTitle(EmunasClass c) => _title(c, part: null);

  String title(EmunasClass c) => _title(c, part: c.part?.number);

  String _title(EmunasClass c, {required int? part}) {
    final repeats = _repeats(c.title);
    final byYear = repeats && c.years.isNotEmpty;
    final byNumber = repeats && (!byYear || _repeats(_dated(c)));
    return _line(c, [
      c.title,
      if (byYear) _years(c),
      if (byNumber && c.number != null) '#${c.number}',
      if (part != null) _isRtl(c) ? 'טייל $part' : 'Part $part',
    ]);
  }

  /// The catalog's heading, the chapter and the year; null when there is
  /// nothing to add to the title.
  String? subtitle(EmunasClass c) {
    final parts = [
      ?c.heading,
      if (c.perek case final perek?) _isRtl(c) ? 'פרק $perek' : 'Perek $perek',
      ?c.subtitle,
      if (c.years.isNotEmpty && !_repeats(c.title)) _years(c),
    ];
    return parts.isEmpty ? null : _line(c, parts);
  }

  /// Yiddish shiurim with a Hebrew-script title read right to left; some
  /// still have English ones.
  static bool _isRtl(EmunasClass c) =>
      c.language != 'en' && startsInHebrew(c.title);

  static String _years(EmunasClass c) =>
      _isRtl(c) ? c.years.map(hebrewYear).join(', ') : c.years.join(', ');

  static String _line(EmunasClass c, List<String> parts) {
    final line = parts.length == 1 ? parts.single : joinIsolated(parts);
    return _isRtl(c) ? rtl(line) : line;
  }
}
