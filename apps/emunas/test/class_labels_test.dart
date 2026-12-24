import 'package:emunas/src/bidi.dart';
import 'package:emunas/src/class_labels.dart';
import 'package:emunas/src/hebrew_year.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/sample_catalog.dart';

/// Without the invisible direction marks.
String _plain(String? s) => s!.replaceAll(RegExp('[\u2066-\u2069]'), '');

void main() {
  test('Hebrew years', () {
    expect(hebrewYear(5749), 'תשמ״ט');
    expect(hebrewYear(5760), 'תש״ס');
    expect(hebrewYear(5715), 'תשט״ו');
    expect(hebrewYear(5716), 'תשט״ז');
    expect(hebrewYear(5775), 'תשע״ה');
    expect(hebrewYear(5800), 'ת״ת');
  });

  group('ClassLabels', () {
    ClassLabels labels(List<EmunasClass> classes) =>
        ClassLabels(sampleCatalog([sampleGroup('g', classes)]));

    test('a title used once stays as it is, the year under it', () {
      final c = sampleClass('a', title: 'Noach', years: [5749], heading: 'H');
      final l = labels([c]);
      expect(l.title(c), 'Noach');
      expect(l.subtitle(c), 'H · 5749');
    });

    test('a repeated title takes its year, then its number', () {
      final a = sampleClass('a', title: 'Bris', years: [5749], number: '1');
      final b = sampleClass('b', title: 'Bris', years: [5750], number: '2');
      final c = sampleClass('c', title: 'Bris', years: [5750], number: '3');
      final d = sampleClass('d', title: 'Bris', number: '4');
      final l = labels([a, b, c, d]);
      expect([a, b, c, d].map(l.title), [
        'Bris · 5749',
        'Bris · 5750 · #2',
        'Bris · 5750 · #3',
        'Bris · #4',
      ]);
      expect(l.subtitle(a), isNull);
    });

    test('the parts of one shiur are not repeats of each other', () {
      final one = sampleClass('a-1', shiurId: 'a', part: (number: 1, of: 2));
      final two = sampleClass('a-2', shiurId: 'a', part: (number: 2, of: 2));
      final l = labels([one, two]);
      expect(l.title(one), 'a · Part 1');
      expect(l.title(two), 'a · Part 2');
      expect(l.shiurTitle(two), 'a');
    });

    test('a Hebrew-script Yiddish shiur reads right to left', () {
      final a = sampleClass('a', language: 'yi', title: 'חנוכה', years: [5749]);
      final b = sampleClass('b', language: 'yi', title: 'חנוכה', years: [5750]);
      final title = labels([a, b]).title(a);
      expect(_plain(title), 'חנוכה · תשמ״ט');
      expect(title, startsWith('\u2067'));
      expect(startsInHebrew('"חנוכה" one'), isTrue);
      expect(startsInHebrew('Chanukah חנוכה'), isFalse);
    });
  });
}
