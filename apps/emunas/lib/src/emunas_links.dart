import 'package:app_shell/app_shell.dart';
import 'package:data_models/data_models.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:l10n/l10n.dart';

import 'emunas_library.dart' show mashgiachName;

/// The classes' pages on the Library website,
/// `/<language>/shiur/<shiur id>/#t=<seconds>`.
///
/// A class recorded in parts is one page there, its time running on through
/// them, and a class for each part here: a link to a part is to the second it
/// begins.
///
/// The app's manifest, its `Runner.entitlements` and the site's `.well-known`
/// files (the emunas repository, `apps/quiet/public`) name the same addresses.
class EmunasLinks extends ClassLinks {
  EmunasLinks(EmunasCatalog catalog) {
    for (final c in catalog.classes) {
      _byId[c.id] = c;
      if (c.part != null) (_parts[c.shiurId] ??= []).add(c);
    }
    for (final parts in _parts.values) {
      parts.sort((a, b) => a.part!.number.compareTo(b.part!.number));
    }
  }

  static const host = 'library.emunas.com';

  final _byId = <String, EmunasClass>{};
  final _parts = <String, List<EmunasClass>>{};

  @override
  Uri of(String lectureId, AppLocalizations words) {
    final c = _byId[lectureId];
    final start = c == null ? null : _startOf(c);
    return Uri(
      scheme: 'https',
      host: host,
      pathSegments: [
        words.localeName,
        'shiur',
        c?.shiurId ?? lectureId.replaceFirst(RegExp(r'-part-\d+$'), ''),
        '',
      ],
      fragment: start == null || start == Duration.zero
          ? null
          // Up, not to end in the part before.
          : 't=${(start.inMicroseconds / Duration.microsecondsPerSecond).ceil()}',
    );
  }

  /// Where [c] begins in the page's time; null when a part before it, which
  /// the catalog leaves out if it can't be played, isn't known.
  Duration? _startOf(EmunasClass c) {
    final number = c.part?.number;
    if (number == null) return Duration.zero;
    final before = _parts[c.shiurId]!.take(number - 1).toList();
    for (var i = 0; i < number - 1; i++) {
      if (before.elementAtOrNull(i)?.part?.number != i + 1) return null;
    }
    return before.fold<Duration>(Duration.zero, (sum, p) => sum + p.duration);
  }

  @override
  String credit(AppLocalizations words) => mashgiachName(words);

  @override
  LinkedClass? read(Uri link) {
    if (link.scheme != 'https' || link.host != host) return null;
    final id = switch (link.pathSegments) {
      [_, 'shiur', final id] || [_, 'shiur', final id, ''] => id,
      _ => '',
    };
    if (id.isEmpty) return null;
    final t = RegExp(r'^t=(\d{1,7}(?:\.\d+)?)$').firstMatch(link.fragment)?[1];
    final at = t == null
        ? null
        : Duration(milliseconds: (double.parse(t) * 1000).round());
    final parts = _parts[id];
    if (parts == null) {
      return LinkedClass(UserTarget.lecture(id), at: _some(at));
    }
    if (at == null) return LinkedClass(UserTarget.series(id));
    for (final part in parts.reversed) {
      final start = _startOf(part);
      if (start != null && start <= at) {
        return LinkedClass(UserTarget.lecture(part.id), at: _some(at - start));
      }
    }
    return LinkedClass(UserTarget.series(id));
  }

  /// The first second is the beginning.
  static Duration? _some(Duration? at) =>
      at == null || at.inSeconds == 0 ? null : at;
}
