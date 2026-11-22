import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/reader/reader_model.dart';
import 'package:text_shell/src/sections/sections.dart';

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

    test('lists the same lines, in the same order, as chapterParagraphs (the '
        'reader\'s line order)', () {
      List<String> flat(List<TextNode> c) => [
        for (final s in flattenChapter(c))
          for (final l in s.lines) l.id,
      ];
      List<String> plain(List<TextNode> c) => [
        for (final g in chapterParagraphs(c))
          for (final l in g.lines) l.id,
      ];
      final interleaved = <TextNode>[
        TextNode(
          label: 'א',
          children: [
            _line('a', 'אחת'),
            TextNode(children: [_line('b', 'שתים')]),
            _line('c', 'שלש'),
            TextNode(
              children: [
                TextNode(label: 'ב', children: [_line('d', 'ארבע')]),
                _line('e', 'חמש'),
              ],
            ),
          ],
        ),
        const TextNode(label: 'ג', children: []),
        TextNode(children: [_line('f', 'שש')]),
      ];
      final fixture = <TextNode>[
        TextNode(
          label: 'הקדמה',
          children: [
            _line('l0', 'שורה'),
            _line('l1', 'שורה'),
            for (var i = 2; i < 30; i++)
              TextNode(children: [_line('l$i', 'שורה')]),
          ],
        ),
      ];
      for (final c in [interleaved, fixture]) {
        expect(plain(c), flat(c));
        expect(
          [for (final s in flattenChapter(c)) s.label],
          [for (final g in chapterParagraphs(c)) g.semanticLabel],
        );
      }
      expect(plain(interleaved), ['a', 'c', 'b', 'e', 'd', 'f']);
    });
  });

  group('chapterHasLabels', () {
    test('finds a label nested deep in the tree', () {
      expect(
        chapterHasLabels([
          TextNode(
            children: [
              _line('a', 'אחת'),
              TextNode(
                children: [
                  TextNode(label: 'עמוק', children: [_line('b', 'שתים')]),
                ],
              ),
            ],
          ),
        ]),
        isTrue,
      );
    });

    test('a chapter of unlabelled lines has none', () {
      expect(
        chapterHasLabels([
          TextNode(children: [_line('a', 'אחת')]),
          TextNode(children: [_line('b', 'שתים')]),
        ]),
        isFalse,
      );
      expect(chapterHasLabels(const []), isFalse);
    });

    test('a blank label does not count, as in flattenChapter', () {
      expect(
        chapterHasLabels([
          TextNode(label: '  ', children: [_line('a', 'אחת')]),
        ]),
        isFalse,
      );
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
      expect(at('A', 5)!.keys, ['l1']); // its intro leads up to it
      expect(at('A', 0)!.keys, ['l1']);
      expect(at('A', 10)!.keys, ['l1']);
      expect(at('A', 24.9)!.keys, ['l1']); // until the next line starts
      expect(at('A', 25)!.keys, ['l2']);
      expect(at('A', 69.9)!.keys, ['l2']); // held 30 s past its end
      expect(at('A', 70), isNull);
      expect(at('C', 6)!.keys, ['l2']);
      expect(at('C', 1)!.keys, ['l2']); // C's intro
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

    test('between two lines of a class the last one read stays current, '
        'however long the gap; after its last line the hold ends it', () {
      final data = ChapterAlignments(
        chapter: 'c',
        lectures: [_alignments().lectures.first],
        lines: [
          for (final (id, start, end) in [
            ('l1', 10.0, 20.0),
            ('l2', 300.0, 310.0),
            ('l3', 310.0, 320.0),
          ])
            ChapterAlignmentsLine(
              lineId: id,
              refs: [
                ChapterAlignmentsRef(
                  lecture: 0,
                  startSeconds: start,
                  endSeconds: end,
                  confidence: 1,
                ),
              ],
            ),
        ],
      );
      final index = ChapterFollowIndex(data);
      List<String>? at(double s) => index
          .currentSpan('A', Duration(milliseconds: (s * 1000).round()))
          ?.keys;
      expect(at(5), ['l1']); // the intro leads up to the first line
      expect(at(10), ['l1']);
      expect(at(200), ['l1']); // explaining l1, far past its 30 s hold
      expect(at(299.9), ['l1']);
      expect(at(300), ['l2']);
      expect(at(320 + holdSeconds - 0.1), ['l3']);
      expect(at(320 + holdSeconds), isNull); // on to another chapter
    });

    test('the first line is current from the start of the class\'s part on '
        'the chapter, not before it', () {
      // A later chapter of the class: its part here starts at 100 s (the
      // earlier minutes read the previous chapter); its first line is at
      // 160 s.
      final data = ChapterAlignments(
        chapter: 'c',
        lectures: [
          ChapterAlignmentsLecture(
            id: 'A',
            url: 'u/A',
            title: 'A',
            seriesId: '0',
            series: 'S0',
            part: '',
            durationSeconds: 400,
            alignment: '',
            chapterStartSeconds: 100,
          ),
        ],
        lines: [
          ChapterAlignmentsLine(
            lineId: 'l1',
            refs: [
              ChapterAlignmentsRef(
                lecture: 0,
                startSeconds: 160,
                endSeconds: 170,
                confidence: 1,
              ),
            ],
          ),
        ],
      );
      final index = ChapterFollowIndex(data);
      List<String>? at(double s) => index
          .currentSpan('A', Duration(milliseconds: (s * 1000).round()))
          ?.keys;
      expect(at(99.9), isNull); // still on the previous chapter
      expect(at(100), ['l1']);
      expect(at(159.9), ['l1']);
      expect(at(170 + holdSeconds - 0.1), ['l1']);
      expect(at(170 + holdSeconds), isNull);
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
    expect(
      q.left(t0.add(const Duration(seconds: 3))),
      const Duration(seconds: 2),
    );
    expect(q.left(t0.add(const Duration(seconds: 9))), Duration.zero);
  });
}
