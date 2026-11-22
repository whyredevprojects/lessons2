import 'package:flutter_test/flutter_test.dart';
import 'package:study_guide/study_guide.dart';

const _t = InlineRun.new;
InlineRun _i(String s) => InlineRun(s, italic: true);
InlineRun _b(String s) => InlineRun(s, bold: true);
InlineRun _bi(String s) => InlineRun(s, bold: true, italic: true);

/// The single paragraph of [s].
List<InlineRun> _one(String s) {
  final p = parseInlineMarkdown(s);
  expect(p, hasLength(1), reason: s);
  return p.single;
}

void main() {
  group('real strings from the study files', () {
    test('italic terms (chapter 9)', () {
      expect(_one('which speaks of the *Malchus* of the *Ein Sof* itself.'), [
        _t('which speaks of the '),
        _i('Malchus'),
        _t(' of the '),
        _i('Ein Sof'),
        _t(' itself.'),
      ]);
    });

    test('a bold quote ending in an italic term: **…*x*** (chapter 9)', () {
      expect(
        _one(
          '**The answer to all this is the matter of the *tzimtzum***. If '
          'it really worked by cause and effect',
        ),
        [
          _b('The answer to all this is the matter of the '),
          _bi('tzimtzum'),
          _t('. If it really worked by cause and effect'),
        ],
      );
    });

    test('a bold quote opening with an italic term: ***x* …** '
        '(chapter 1)', () {
      expect(_one('***Daas* too has length, width and depth**: **there'), [
        _bi('Daas'),
        _b(' too has length, width and depth'),
        _t(': **there'),
      ]);
    });

    test('bold and italic both ways round: ***x* … *y*** (chapter 9)', () {
      expect(
        _one(
          'What does it mean that ***Malchus* of *Asiya*** is **"the King '
          'who alone is exalted"**?',
        ),
        [
          _t('What does it mean that '),
          _bi('Malchus'),
          _b(' of '),
          _bi('Asiya'),
          _t(' is '),
          _b('"the King who alone is exalted"'),
          _t('?'),
        ],
      );
    });

    test('italics inside a bold quote, then plain (chapter 9)', () {
      expect(
        _one('by Him, ***Atzilus* and *Asiya* are** *mamash* the same thing.'),
        [
          _t('by Him, '),
          _bi('Atzilus'),
          _b(' and '),
          _bi('Asiya'),
          _b(' are'),
          _t(' '),
          _i('mamash'),
          _t(' the same thing.'),
        ],
      );
    });

    test('editorial brackets are literal (chapters 1, 9, 10)', () {
      expect(
        _one('About this it is said, "*Chachma* is [found] from *ayin*":'),
        [
          _t('About this it is said, "'),
          _i('Chachma'),
          _t(' is [found] from '),
          _i('ayin'),
          _t('":'),
        ],
      );
      expect(
        _one(
          'And this is "You are One, and not in a count": [the count of] '
          'ten.',
        ),
        [
          _t(
            'And this is "You are One, and not in a count": [the count of] '
            'ten.',
          ),
        ],
      );
      expect(_one('Costello goes [he acts out the sputtering]. Why'), [
        _t('Costello goes [he acts out the sputtering]. Why'),
      ]);
    });

    test('paragraphs at blank lines (the chapter 9 overview)', () {
      final p = parseInlineMarkdown(
        'Chapter 9 asks the obvious question. Below there is change, from '
        '*din* to *chesed*.\n\nThe answer is the *tzimtzum*.',
      );
      expect(p, [
        [
          _t(
            'Chapter 9 asks the obvious question. Below there is change, '
            'from ',
          ),
          _i('din'),
          _t(' to '),
          _i('chesed'),
          _t('.'),
        ],
        [_t('The answer is the '), _i('tzimtzum'), _t('.')],
      ]);
    });
  });

  group('unmatched stars stay literal', () {
    test('a lone star', () {
      expect(_one('5 * 3 is 15'), [_t('5 * 3 is 15')]);
      expect(_one('a footnote*'), [_t('a footnote*')]);
      expect(_one('*not closed'), [_t('*not closed')]);
    });

    test('an unclosed bold before a closed italic', () {
      expect(_one('**open and *shut*'), [_t('**open and '), _i('shut')]);
    });

    test('a star facing a space opens nothing', () {
      expect(_one('* a *b*'), [_t('* a '), _i('b')]);
    });

    test('a leftover star of an uneven pair', () {
      expect(_one('**bold*'), [_t('*'), _i('bold')]);
    });
  });

  test('blank paragraphs dropped, a single line break reads as a space', () {
    expect(parseInlineMarkdown('one\nline\n\n \n\n*two*\n'), [
      [_t('one line')],
      [_i('two')],
    ]);
    expect(parseInlineMarkdown(''), isEmpty);
  });

  test('InlineText parses once and gives its plain text', () {
    final text = InlineText('**a *b*** c\n\nd');
    expect(identical(text.paragraphs, text.paragraphs), isTrue);
    expect(text.plain, 'a b c\n\nd');
  });
}
