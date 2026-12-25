/// Lets a Hebrew-script text keep its own direction inside the app's
/// left-to-right screens, which lay out titles as plain strings. The marks
/// are invisible.
library;

const _rightToLeft = '\u2067'; // RLI
const _firstStrong = '\u2068'; // FSI
const _end = '\u2069'; // PDI

final _hebrew = RegExp('[\u05D0-\u05EA]');
final _letter = RegExp('[A-Za-z\u05D0-\u05EA]');

/// [text] laid out in the direction of its first letter.
String directed(String text) {
  final first = _letter.firstMatch(text);
  return first != null && _hebrew.hasMatch(first[0]!)
      ? '$_rightToLeft$text$_end'
      : text;
}

/// Joins [parts] so that Hebrew in one doesn't reorder the others.
String joinIsolated(Iterable<String> parts) => parts
    .map((p) => _hebrew.hasMatch(p) ? '$_firstStrong$p$_end' : p)
    .join(' · ');
