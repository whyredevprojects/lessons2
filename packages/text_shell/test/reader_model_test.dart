import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/reader/reader_model.dart';

TextLine _line(String id, String text) => TextLine(id: id, text: text);

ChapterAlignments _alignments() => ChapterAlignments(
  chapter: 'c',
  lectures: [
    for (final (id, series) in [('A', '0'), ('B', '0'), ('C', '7')])
      ChapterAlignmentsLecture(
        id: id,
        url: 'u/$id',
        title: id,
        seriesId: series,
        series: 'S$series',
        part: '',
        durationSeconds: 100,
        alignment: '',
      ),
  ],
  lines: [
    ChapterAlignmentsLine(
      lineId: 'l1',
      refs: [
        ChapterAlignmentsRef(
          lecture: 0,
          startSeconds: 10,
          endSeconds: 20,
          confidence: 1,
        ),
      ],
    ),
    ChapterAlignmentsLine(
      lineId: 'l2',
      refs: [
        ChapterAlignmentsRef(
          lecture: 0,
          startSeconds: 25,
          endSeconds: 40,
          confidence: 1,
        ),
        ChapterAlignmentsRef(
          lecture: 2,
          startSeconds: 5,
          endSeconds: 9,
          confidence: 0.5,
        ),
      ],
    ),
    const ChapterAlignmentsLine(lineId: 'l3', refs: []),
  ],
);

void main() {
  group('cleanLineText', () {
    test('strips footnote digit runs and collapses whitespace', () {
      expect(cleanLineText(' אור 12 פשוט3  בתכלית\n'), 'אור פשוט בתכלית');
      expect(cleanLineText("(י) ומעתה"), '(י) ומעתה');
    });
  });

  group('flattenChapter', () {
    test('numbers sections hierarchically, keeps own lines, skips empties', () {
      final chapter = <TextNode>[
        TextNode(
          label: 'הקדמה',
          children: [
            _line('a', 'אחת1'),
            _line('b', 'שתים'),
            TextNode(children: [_line('c', 'שלש')]),
            // Neither lines nor label: skipped but numbered (1.2), children
            // listed.
            TextNode(
              children: [
                TextNode(label: ' עמוק ', children: [_line('d', 'ארבע')]),
              ],
            ),
          ],
        ),
        // Label only.
        TextNode(
          label: 'דוגמא',
          children: [
            TextNode(children: [_line('e', 'חמש')]),
          ],
        ),
      ];
      final out = flattenChapter(chapter);
      expect(
        [for (final s in out) s.number],
        ['1', '1.1', '1.2.1', '2', '2.1'],
      );
      expect([for (final s in out) s.depth], [1, 2, 3, 1, 2]);
      expect(out[0].label, 'הקדמה');
      expect(out[0].lines, const [
        ReaderLine('a', 'אחת'),
        ReaderLine('b', 'שתים'),
      ]);
      expect(out[0].isParagraphs, isTrue);
      expect(out[1].label, isNull);
      expect(out[1].isParagraphs, isFalse);
      expect(out[2].label, 'עמוק');
      expect(out[3].labelOnly, isTrue);
      expect(out[4].lines.single.id, 'e');
    });

    test('an empty chapter flattens to nothing', () {
      expect(flattenChapter(const []), isEmpty);
    });
  });

  group('ChapterFollowIndex', () {
    test('playable lines are those with refs', () {
      expect(ChapterFollowIndex(_alignments()).playableLines, {'l1', 'l2'});
    });

    test('current span follows the position of the class in the player', () {
      final index = ChapterFollowIndex(_alignments());
      Span? at(String? id, double s) =>
          index.currentSpan(id, Duration(milliseconds: (s * 1000).round()));
      expect(at('A', 5), isNull); // before the first line
      expect(at('A', 10)!.keys, ['l1']);
      expect(at('A', 24.9)!.keys, ['l1']); // until the next line starts
      expect(at('A', 25)!.keys, ['l2']);
      expect(at('A', 69.9)!.keys, ['l2']); // held 30 s past its end
      expect(at('A', 70), isNull);
      expect(at('C', 6)!.keys, ['l2']);
      expect(at('B', 10), isNull); // no lines here
      expect(at('Z', 10), isNull); // not in this chapter
      expect(at(null, 10), isNull);
    });

    test('spans are computed once per class, and the span is stable', () {
      final index = ChapterFollowIndex(_alignments());
      expect(identical(index.spansFor('A'), index.spansFor('A')), isTrue);
      expect(
        identical(
          index.currentSpan('A', const Duration(seconds: 11)),
          index.currentSpan('A', const Duration(seconds: 19)),
        ),
        isTrue,
      );
    });

    test('lecture looks up the chapter entry', () {
      final index = ChapterFollowIndex(_alignments());
      expect(index.lecture('C')!.seriesId, '7');
      expect(index.lecture('Z'), isNull);
    });
  });

  test('ScrollQuiet waits 5 s after a hand scroll', () {
    final q = ScrollQuiet();
    final t0 = DateTime(2026);
    expect(q.isQuiet(t0), isTrue);
    q.userScrolled(t0);
    expect(q.isQuiet(t0.add(const Duration(seconds: 4))), isFalse);
    expect(q.isQuiet(t0.add(const Duration(seconds: 5))), isTrue);
  });
}
