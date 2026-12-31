/// The words of [text] as [plainText] has them, each with the space before it:
/// so a text that contains one has a word that begins with it.
List<String> searchWords(String text) => [
  for (final w in plainText(text).split(' '))
    if (w.isNotEmpty) ' $w',
];

/// Vowels and their like, quotes, geresh and gershayim.
bool _isMark(int c) =>
    (c >= 0x591 && c <= 0x5bd) ||
    (c >= 0x5bf && c <= 0x5c7) ||
    const {
      0x22, 0x27, 0x5f3, 0x5f4, 0x2018, 0x2019, 0x201c, 0x201d, //
    }.contains(c);

final _letterOrNumber = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// Of the characters met so far that are neither ASCII nor alef to tav.
final _others = <int, bool>{};

bool _isInWord(int c) =>
    (c >= 0x5d0 && c <= 0x5ea) || // א to ת
    (c >= 0x61 && c <= 0x7a) || // a to z
    (c >= 0x30 && c <= 0x39) || // 0 to 9
    (c > 0x7f &&
        (_others[c] ??= _letterOrNumber.hasMatch(String.fromCharCode(c))));

/// [text] in small letters, without vowels, gershayim or punctuation, a space
/// before each word.
///
/// A letter at a time: the first search does this to every title there is, and
/// regular expressions over all of them held up the screen.
String plainText(String text) {
  final plain = StringBuffer();
  var between = true;
  for (final c in text.toLowerCase().runes) {
    if (_isInWord(c)) {
      if (between) plain.write(' ');
      between = false;
      plain.writeCharCode(c);
    } else if (!_isMark(c)) {
      between = true;
    }
  }
  return plain.toString();
}
