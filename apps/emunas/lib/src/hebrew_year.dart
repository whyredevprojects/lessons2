/// A Hebrew year in Hebrew letters, without the thousands: 5749 is תשמ״ט.
String hebrewYear(int year) {
  var rest = year % 1000;
  final letters = StringBuffer();
  void take(int value, String letter) {
    while (rest >= value) {
      letters.write(letter);
      rest -= value;
    }
  }

  take(400, 'ת');
  const hundreds = ['', 'ק', 'ר', 'ש'];
  letters.write(hundreds[rest ~/ 100]);
  rest %= 100;
  // 15 and 16 are written 9+6 and 9+7.
  if (rest == 15 || rest == 16) {
    letters.write(rest == 15 ? 'טו' : 'טז');
  } else {
    const tens = ['', 'י', 'כ', 'ל', 'מ', 'נ', 'ס', 'ע', 'פ', 'צ'];
    const ones = ['', 'א', 'ב', 'ג', 'ד', 'ה', 'ו', 'ז', 'ח', 'ט'];
    letters
      ..write(tens[rest ~/ 10])
      ..write(ones[rest % 10]);
  }

  final word = letters.toString();
  if (word.length < 2) return '$word׳';
  final last = word.length - 1;
  return '${word.substring(0, last)}״${word.substring(last)}';
}
