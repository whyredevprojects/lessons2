import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/home/chapter_outline.dart';

TextLine _line(String id) => TextLine(id: id, text: 'text $id');

void main() {
  // 1 פתיחה        a
  // 2 (unlabelled) b
  //   2.1 משל      (label only)
  //     2.1.1 —    c
  //   2.2 נמשל     d
  // 3 סוף          (label only, nothing after)
  final chapter = <TextNode>[
    TextNode(label: 'פתיחה', children: [_line('a')]),
    TextNode(
      children: [
        _line('b'),
        TextNode(
          label: 'משל',
          children: [
            TextNode(children: [_line('c')]),
          ],
        ),
        TextNode(label: ' נמשל ', children: [_line('d')]),
      ],
    ),
    const TextNode(label: 'סוף', children: []),
  ];

  group('ChapterOutline', () {
    final outline = ChapterOutline.of(chapter);

    test('numbers labelled sections like the site, counting unlabelled '
        'ones', () {
      expect(outline.sections, const [
        OutlineSection(number: '1', label: 'פתיחה', firstLineId: 'a'),
        OutlineSection(number: '2.1', label: 'משל', firstLineId: 'c'),
        OutlineSection(number: '2.2', label: 'נמשל', firstLineId: 'd'),
        OutlineSection(number: '3', label: 'סוף'),
      ]);
      expect([for (final s in outline.sections) s.depth], [0, 1, 1, 0]);
    });

    test('top labels are the depth-0 ones', () {
      expect(outline.topLabels, ['פתיחה', 'סוף']);
    });

    test('a line\'s section is its innermost labelled ancestor', () {
      expect(outline.sectionAt('a')?.number, '1');
      expect(outline.sectionAt('b'), isNull);
      expect(outline.sectionAt('c')?.label, 'משל');
      expect(outline.sectionAt('d')?.number, '2.2');
      expect(outline.sectionAt('missing'), isNull);
    });

    test('line text and first line', () {
      expect(outline.firstLineId, 'a');
      expect(outline.lineText('c'), 'text c');
      expect(outline.lineText('missing'), isNull);
    });

    test('a label-only section starts at the next line', () {
      final o = ChapterOutline.of([
        const TextNode(label: 'כותרת', children: []),
        TextNode(children: [_line('x')]),
      ]);
      expect(o.sections.single.firstLineId, 'x');
      expect(o.sectionAt('x'), isNull);
    });

    test('an empty chapter', () {
      final o = ChapterOutline.of(const []);
      expect(o.sections, isEmpty);
      expect(o.firstLineId, isNull);
    });
  });

  group('readableSnippet', () {
    test('strips footnote digits and collapses spaces', () {
      expect(readableSnippet(' אחד12  שנים\t3 שלש '), 'אחד שנים שלש');
    });

    test('cuts at a word boundary', () {
      expect(readableSnippet('אבג דהו זחט', maxChars: 8), 'אבג דהו…');
      expect(readableSnippet('אבגדהוזחט', maxChars: 4), 'אבגד…');
      expect(readableSnippet('קצר', maxChars: 10), 'קצר');
    });
  });

  test('ChapterClasses sums up an alignment index', () {
    ChapterAlignmentsLecture l(String id, String series) =>
        ChapterAlignmentsLecture(
          id: id,
          url: 'u',
          title: id,
          seriesId: series,
          series: 'Teacher $series',
          part: '',
          durationSeconds: 1,
          alignment: '',
        );
    final c = ChapterClasses.of(
      ChapterAlignments(
        chapter: 'c',
        lectures: [l('1', 'A'), l('2', 'B'), l('3', 'A')],
        lines: const [],
      ),
    );
    expect(c.classes, 3);
    expect(c.teachers, ['Teacher A', 'Teacher B']);
    expect(c.description, '3 classes: Teacher A, Teacher B');
  });
}
