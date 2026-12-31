import 'package:class_search/class_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('names are searched as plain words', () {
    const plain = {
      '': '',
      ' ״ - ': '',
      'Tanya, Ch. 12': ' tanya ch 12',
      "The Rebbe's  Ma'amar": ' the rebbes maamar',
      'ד״ה בְּרֵאשִׁית ה׳תשי"א': ' דה בראשית התשיא',
      'פרק־א (ב)': ' פרק א ב',
      'Café – ½ Ünï': ' café ½ ünï',
      '🎵 ניגון': ' ניגון',
    };
    for (final MapEntry(key: text, :value) in plain.entries) {
      expect(plainText(text), value, reason: text);
    }
  });

  test('words are found by how they begin', () {
    expect(searchWords('Ta 12'), [' ta', ' 12']);
    expect(searchWords(' " '), isEmpty);
  });
}
