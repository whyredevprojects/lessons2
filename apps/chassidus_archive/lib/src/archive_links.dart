import 'package:app_shell/app_shell.dart';
import 'package:data_models/data_models.dart';
import 'package:l10n/l10n.dart';

/// The classes' pages on the archive's website, `/r/<id>`: its ids are the
/// app's. The site shows each in the reader's own language.
///
/// The app's manifest, its `Runner.entitlements` and the site's `.well-known`
/// files (chassidus-archive, `sites/apps/archive`) name the same addresses.
class ArchiveLinks extends ClassLinks {
  const ArchiveLinks();

  static const host = 'archive.shiurim.torahlearningtools.com';

  @override
  Uri of(String lectureId, AppLocalizations words) =>
      Uri(scheme: 'https', host: host, pathSegments: ['r', lectureId]);

  @override
  LinkedClass? read(Uri link) {
    if (link.scheme != 'https' || link.host != host) return null;
    return switch (link.pathSegments) {
      ['r', final id] || ['r', final id, ''] when id.isNotEmpty => LinkedClass(
        UserTarget.lecture(id),
        at: _time(RegExp(r'(?:^|&)t=([\d:.]+)').firstMatch(link.query)?[1]),
      ),
      _ => null,
    };
  }

  /// The site's `?t=`: seconds, `12:34` or `1:02:03`.
  static Duration? _time(String? t) {
    if (t == null ||
        !RegExp(r'^\d+(\.\d+)?$|^\d+(:\d{1,2}){1,2}$').hasMatch(t)) {
      return null;
    }
    final seconds = t
        .split(':')
        .fold(0, (sum, part) => sum * 60 + double.parse(part).floor());
    return seconds == 0 ? null : Duration(seconds: seconds);
  }
}
