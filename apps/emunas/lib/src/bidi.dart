/// Lets a Hebrew-script text keep its own direction inside the app's
/// left-to-right screens, which lay out titles as plain strings. The marks
/// are invisible.
library;

const _rightToLeft = '\u2067'; // RLI
const _firstStrong = '\u2068'; // FSI
const _end = '\u2069'; // PDI

final _hebrew = RegExp('[\u05D0-\u05EA]');
final _letter = RegExp('[A-Za-z\u05D0-\u05EA]');

/// Whether the first letter of [text] is Hebrew.
bool startsInHebrew(String text) {
  final first = _letter.firstMatch(text);
  return first != null && _hebrew.hasMatch(first[0]!);
}

/// [text] laid out right to left.
String rtl(String text) => '$_rightToLeft$text$_end';

/// Joins [parts] so that Hebrew in one doesn't reorder the others.
String joinIsolated(Iterable<String> parts) => parts
    .map((p) => _hebrew.hasMatch(p) ? '$_firstStrong$p$_end' : p)
    .join(' · ');
