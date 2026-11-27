import 'package:flutter_test/flutter_test.dart';
import 'package:study_guide/study_guide.dart';

import 'fixtures.dart';

/// [items] in short: H header, T/S a section's title and summary, P a
/// passage header, R its phrases, B<n> a block, D<n> a divider to class n,
/// F the footer.
List<String> _short(GuideItems items) => [
  for (final i in items.items)
    switch (i) {
      GuideHeaderItem() => 'H',
      SectionTitleItem(:final section, :final collapsed) =>
        'T$section${collapsed ? '-' : ''}',
      SectionSummaryItem(:final section) => 'S$section',
      PassageHeaderItem(:final section, :final passage) => 'P$section.$passage',
      PhrasesItem() => 'R',
      BlockItem(:final block) => 'B$block',
      LectureDividerItem(:final ordinal) => 'D$ordinal',
      GuideFooterItem() => 'F',
    },
];

void main() {
  final guide = chapter09();

  test('the guide in order, a divider where the next class takes over', () {
    final items = GuideItems(guide, lectures: const [class058, class059]);
    expect(_short(items), [
      'H',
      'T0',
      'S0',
      'P0.0',
      'R',
      'B0',
      'P0.1',
      'R',
      'B1',
      'B2',
      'T1',
      'S1',
      'P1.0',
      'R',
      'B3',
      'B4',
      'T2',
      'S2',
      // Read without translating: no phrase table.
      'P2.0',
      'B5',
      'B6',
      'D2',
      'B7',
      'T3',
      'S3',
      'P3.0',
      'R',
      'B8',
      'B9',
      'F',
    ]);
    final divider = items.items.whereType<LectureDividerItem>().single;
    expect(divider.lectureId, class059);
  });

  test('without the translation: no phrase tables, the rest the same', () {
    final all = _short(GuideItems(guide));
    final items = GuideItems(guide, phrases: false);
    expect(_short(items), [
      for (final i in all)
        if (i != 'R') i,
    ]);
    expect(items.items[items.itemOfBlock(4)!], isA<BlockItem>());
  });

  test('blocks and lines map to their items', () {
    final items = GuideItems(guide);
    expect(items.items[items.itemOfBlock(4)!], isA<BlockItem>());
    expect((items.items[items.itemOfBlock(4)!] as BlockItem).block, 4);
    expect(items.itemOfBlock(99), isNull);
    final header = items.items[items.itemOfLine('jsfqslxf')!];
    expect(header, isA<PassageHeaderItem>());
    expect((header as PassageHeaderItem).passage, 1);
    expect(items.itemOfLine('zzzzzzzz'), isNull);
  });

  test('each item stands for the lines of its passage', () {
    final items = GuideItems(guide, lectures: const [class058, class059]);
    final short = _short(items);
    List<String> lines(int s, int p) => guide.sections[s].passages[p].lines;
    expect(items.linesOf(short.indexOf('H')), isEmpty);
    expect(items.linesOf(short.indexOf('F')), isEmpty);
    expect(items.linesOf(-1), isEmpty);
    expect(items.linesOf(short.length), isEmpty);
    // A section's title and summary: its first passage.
    expect(items.linesOf(short.indexOf('T1')), lines(1, 0));
    expect(items.linesOf(short.indexOf('S1')), lines(1, 0));
    // A passage's header, phrases and blocks: the passage.
    final p01 = short.indexOf('P0.1');
    expect(items.linesOf(p01), lines(0, 1));
    expect(short[p01 + 1], 'R');
    expect(items.linesOf(p01 + 1), lines(0, 1));
    expect(items.linesOf(short.indexOf('B2')), lines(0, 1));
    // A divider: the block after it.
    final divider = short.indexOf('D2');
    expect(short[divider + 1], 'B7');
    expect(items.linesOf(divider), items.linesOf(divider + 1));
    expect(items.linesOf(divider), isNotEmpty);
    expect(items.firstLineOf(p01), lines(0, 1).first);
    expect(items.firstLineOf(short.indexOf('H')), isNull);

    // A folded section's title: its first passage.
    final folded = GuideItems(guide, collapsed: const {1});
    expect(folded.linesOf(_short(folded).indexOf('T1-')), lines(1, 0));
  });

  test('a passage\'s header (or a folded section\'s title) is the item of '
      'its own first line', () {
    for (final collapsed in [
      const <int>{},
      const {1, 3},
    ]) {
      final items = GuideItems(guide, collapsed: collapsed);
      var checked = 0;
      for (final (i, item) in items.items.indexed) {
        if (item is PassageHeaderItem ||
            (item is SectionTitleItem && item.collapsed)) {
          expect(items.itemOfLine(items.firstLineOf(i)!), i, reason: '$i');
          checked++;
        }
      }
      expect(checked, greaterThan(3));
    }
  });

  test('a text line no passage has counts as the passage before it, else '
      'the first', () {
    final items = GuideItems(guide);
    final first = guide.sections[0].passages[0].lines.first;
    final later = guide.sections[1].passages[0].lines.last;
    final order = ['before', first, 'gap', later, 'after'];
    expect(items.itemOfTextLine(first, order), items.itemOfLine(first));
    expect(items.itemOfTextLine('gap', order), items.itemOfLine(first));
    expect(items.itemOfTextLine('after', order), items.itemOfLine(later));
    expect(items.itemOfTextLine('before', order), items.itemOfLine(first));
    expect(items.itemOfTextLine('nowhere', order), items.itemOfLine(first));
    // Folded: the section's title.
    final folded = GuideItems(guide, collapsed: const {1});
    expect(
      folded.itemOfTextLine('after', order),
      _short(folded).indexOf('T1-'),
    );
  });

  test('classes are numbered by the index\'s order, else as first cited', () {
    expect(
      GuideItems(guide).items.whereType<LectureDividerItem>().single.ordinal,
      2,
    );
    expect(
      GuideItems(
        guide,
        lectures: const [class059, class058],
      ).items.whereType<LectureDividerItem>().single.ordinal,
      1,
    );
  });

  test('a collapsed section shows its title only; its blocks and lines map '
      'to it', () {
    final items = GuideItems(guide, collapsed: const {1});
    final short = _short(items);
    expect(short.sublist(short.indexOf('T1-'), short.indexOf('T2')), ['T1-']);
    final title = short.indexOf('T1-');
    expect(items.itemOfBlock(3), title);
    expect(items.itemOfBlock(4), title);
    expect(items.itemOfLine('fqrwiien'), title);
    expect(items.itemOfBlock(5), short.indexOf('B5'));
  });

  test('a passage read without translating (Hebrew phrases only) has no '
      'phrase item', () {
    StudyGuidePassage passage(String line, {String? en}) => StudyGuidePassage(
      lines: [line],
      blocks: const [],
      phrases: [
        StudyGuidePhrase(he: 'שורה', en: en, lines: [line]),
      ],
    );
    final g = StudyGuide(
      overview: '',
      status: StudyGuideStatus.draft,
      series: 's',
      chapter: 'chapter_01',
      title: 'T',
      sections: [
        StudyGuideSection(
          summary: '',
          title: 'S',
          passages: [
            passage('aaaaaaaa'),
            passage('bbbbbbbb', en: '  '),
            passage('cccccccc', en: 'A line'),
          ],
        ),
      ],
    );
    expect(g.sections[0].passages[0].hasTranslation, isFalse);
    expect(g.sections[0].passages[1].hasTranslation, isFalse);
    expect(g.sections[0].passages[2].hasTranslation, isTrue);
    expect(_short(GuideItems(g)), [
      'H',
      'T0',
      'P0.0',
      'P0.1',
      'P0.2',
      'R',
      'F',
    ]);
  });

  test('passages without phrases have no phrase item; blocks without audio '
      'never divide', () {
    final g = StudyGuide(
      overview: '',
      status: StudyGuideStatus.draft,
      series: 's',
      chapter: 'chapter_01',
      title: 'T',
      sections: [
        StudyGuideSection(
          summary: '',
          title: 'S',
          passages: [
            StudyGuidePassage(
              blocks: const [],
              lines: const ['aaaaaaaa'],
              skip: const StudyGuidePassageSkip(
                reason: StudyGuidePassageSkipReason.noRecording,
              ),
            ),
            StudyGuidePassage(
              lines: const ['bbbbbbbb'],
              blocks: [
                StudyGuideBlock(
                  kind: StudyGuideBlockKind.explanation,
                  text: 'a',
                  audio: const [
                    StudyGuideAudio(lecture: 'A', start: 0, end: 1),
                  ],
                ),
                StudyGuideBlock(
                  audio: const [],
                  kind: StudyGuideBlockKind.aside,
                  text: 'b',
                ),
                StudyGuideBlock(
                  kind: StudyGuideBlockKind.explanation,
                  text: 'c',
                  audio: const [
                    StudyGuideAudio(lecture: 'A', start: 1, end: 2),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
    expect(_short(GuideItems(g)), [
      'H',
      'T0',
      'P0.0',
      'P0.1',
      'B0',
      'B1',
      'B2',
      'F',
    ]);
  });
}
