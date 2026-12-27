/// Keeps mixed Hebrew and English in order in plain strings, whichever way
/// the screen reads. The marks are invisible.
library;

const _rightToLeft = '\u2067'; // RLI
const _leftToRight = '\u2066'; // LRI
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

/// [text] laid out left to right.
String ltr(String text) => '$_leftToRight$text$_end';

/// [text] laid out in the direction of its first letter, on any screen.
/// English that no screen could reorder stays as it is.
String directed(String text) => startsInHebrew(text)
    ? rtl(text)
    : _plain.hasMatch(text)
    ? text
    : ltr(text);

final _plain = RegExp(r'^[A-Za-z]([^\u05D0-\u05EA]*[A-Za-z0-9])?$');

/// [text], from the data, set into a sentence of the interface.
String isolated(String text) => '$_firstStrong$text$_end';

/// Joins [parts] so that none reorders the others.
String joinIsolated(List<String> parts) => parts.length == 1
    ? directed(parts.single)
    : parts.map(isolated).join(' · ');
