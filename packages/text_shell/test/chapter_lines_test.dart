import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/home/chapter_classes.dart';
import 'package:text_shell/src/text/chapter_lines.dart';

TextLine _line(String id) => TextLine(id: id, text: 'text ${id}1');

void main() {
  group('chapterParagraphs', () {
    // A node's own lines come before its children's, whatever order the
    // format interleaves them in.
    final chapter = <TextNode>[
      TextNode(
        label: ' פתיחה ',
        children: [
          _line('a'),
          TextNode(children: [_line('b')]),
          _line('c'),
          // Neither lines nor label: left out, its children kept.
          TextNode(
            children: [
              TextNode(label: 'עמוק', children: [_line('d')]),
            ],
          ),
        ],
      ),
      const TextNode(label: 'כותרת', children: []),
      TextNode(children: [_line('e')]),
    ];

    test('groups each node\'s own lines, in reading order', () {
      final groups = chapterParagraphs(chapter);
      expect(
        [for (final g in groups) g.lines.map((l) => l.id).join()],
        ['ac', 'b', 'd', '', 'e'],
      );
      expect(
        [for (final g in groups) g.semanticLabel],
        ['פתיחה', null, 'עמוק', 'כותרת', null],
      );
      expect(groups.first.lines.first, const ReaderLine('a', 'text a'));
    });

    test('computed once per chapter', () {
      expect(
        identical(chapterParagraphs(chapter), chapterParagraphs(chapter)),
        isTrue,
      );
    });

    test('line texts in reading order', () {
      expect(chapterLineTexts(chapter).keys, ['a', 'c', 'b', 'd', 'e']);
      expect(chapterLineTexts(chapter)['d'], 'text d');
      expect(chapterLineTexts(const []), isEmpty);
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
    expect(
      c.description(englishWords).replaceAll(RegExp('[\u2066-\u2069]'), ''),
      '3 classes: Teacher A, Teacher B',
    );
  });
}
