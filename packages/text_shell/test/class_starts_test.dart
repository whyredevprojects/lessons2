import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/reader/reader_providers.dart';
import 'package:text_shell/text_shell_testing.dart';

/// Where the reader offers a class's start on its first line: classes of
/// the teacher in effect that talk a while before it (`playStart`).

ChapterAlignmentsLecture _lecture(
  String id,
  String series, {
  double? chapterStart = 0,
}) => ChapterAlignmentsLecture(
  id: id,
  url: 'u/$id',
  title: 'Part $id',
  seriesId: series,
  series: 'Teacher $series',
  part: '',
  durationSeconds: 1000,
  alignment: '',
  chapterStartSeconds: chapterStart,
);

ChapterAlignmentsRef _ref(int lecture, double start, double end) =>
    ChapterAlignmentsRef(
      lecture: lecture,
      startSeconds: start,
      endSeconds: end,
      confidence: 1,
    );

/// Teacher 0: class A reads l1 at 40 s (then l2), class C reads l3 at 5 s,
/// class D (part from 30 s, the second chapter of its tape) reads l5 at
/// 90 s, class E (no part start published) reads l6 at 300 s. Teacher 7:
/// class B reads l4 at 100 s.
final _alignments = ChapterAlignments(
  chapter: 'chapter_01',
  lectures: [
    _lecture('A', '0'),
    _lecture('B', '7'),
    _lecture('C', '0'),
    _lecture('D', '0', chapterStart: 30),
    _lecture('E', '0', chapterStart: null),
  ],
  lines: [
    ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 40, 50)]),
    ChapterAlignmentsLine(lineId: 'l2', refs: [_ref(0, 50, 60)]),
    ChapterAlignmentsLine(lineId: 'l3', refs: [_ref(2, 5, 10)]),
    ChapterAlignmentsLine(lineId: 'l4', refs: [_ref(1, 100, 110)]),
    ChapterAlignmentsLine(lineId: 'l5', refs: [_ref(3, 90, 95)]),
    ChapterAlignmentsLine(lineId: 'l6', refs: [_ref(4, 300, 310)]),
  ],
);

final _text = <TextNode>[
  TextNode(
    children: [for (var i = 1; i <= 6; i++) TextLine(id: 'l$i', text: 'שורה')],
  ),
];

void main() {
  test('the teacher\'s classes with a long lead-in get their start on their '
      'first line; a short one and another teacher\'s do not', () async {
    final container = await readerTestContainer(
      text: _text,
      alignments: _alignments,
    );
    addTearDown(container.dispose);
    container.listen(readerClassStartsProvider('chapter_01'), (_, _) {});
    await container.read(chapterFollowIndexProvider('chapter_01').future);

    expect(container.read(readerClassStartsProvider('chapter_01')), {
      'l1': const ClassStart(
        lectureId: 'A',
        start: Duration.zero,
        earlier: Duration(seconds: 40),
      ),
      'l5': const ClassStart(
        lectureId: 'D',
        start: Duration(seconds: 30),
        earlier: Duration(seconds: 60),
      ),
    });
  });

  test('it follows the teacher of the chosen class', () async {
    final container = await readerTestContainer(
      text: _text,
      alignments: _alignments,
      playing: ('B', const Duration(seconds: 100)),
    );
    addTearDown(container.dispose);
    container.listen(readerClassStartsProvider('chapter_01'), (_, _) {});
    await container.read(chapterFollowIndexProvider('chapter_01').future);
    expect(container.read(playbackProvider).currentLecture?.id, 'B');

    expect(container.read(readerClassStartsProvider('chapter_01')), {
      'l4': const ClassStart(
        lectureId: 'B',
        start: Duration.zero,
        earlier: Duration(seconds: 100),
      ),
    });
  });

  test('two classes starting on one line: the chosen one, else the first', () {
    final data = ChapterAlignments(
      chapter: 'chapter_01',
      lectures: [_lecture('A', '0'), _lecture('C', '0')],
      lines: [
        ChapterAlignmentsLine(
          lineId: 'l1',
          refs: [_ref(0, 40, 50), _ref(1, 60, 70)],
        ),
      ],
    );
    expect(classStartsOn(data, null, '0')['l1']?.lectureId, 'A');
    expect(classStartsOn(data, 1, '0')['l1']?.lectureId, 'C');
    expect(classStartsOn(data, null, null), isEmpty);
  });
}
