import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart'
    show
        ChapterAlignments,
        ChapterAlignmentsLecture,
        ChapterAlignmentsLine,
        ChapterAlignmentsRef;
import 'package:study_guide/study_guide.dart';
import 'package:text_shell/text_shell_plugin.dart' show ClassStart;

// Where the guide starts a class: its first block, and the text's rule for
// a class's first line applied there.

/// A guide of one passage whose blocks are [audio], each block's entries.
StudyGuide _guide(List<List<StudyGuideAudio>> audio) => StudyGuide(
  overview: '',
  status: StudyGuideStatus.draft,
  series: 's',
  chapter: 'chapter_10',
  title: 'T',
  sections: [
    StudyGuideSection(
      summary: '',
      title: 'S',
      passages: [
        StudyGuidePassage(
          lines: const ['aaaaaaaa'],
          blocks: [
            for (final a in audio)
              StudyGuideBlock(
                kind: StudyGuideBlockKind.explanation,
                text: 'x',
                audio: a,
              ),
          ],
        ),
      ],
    ),
  ],
);

StudyGuideAudio _a(String lecture, double start) =>
    StudyGuideAudio(lecture: lecture, start: start, end: start + 20);

ChapterAlignmentsLecture _lecture(String id, double? chapterStart) =>
    ChapterAlignmentsLecture(
      id: id,
      url: 'u/$id',
      title: id,
      seriesId: '90',
      series: 'Walters',
      part: '',
      durationSeconds: 1600,
      alignment: '',
      chapterStartSeconds: chapterStart,
    );

/// As chapter 10 of the 2020 series: class 3 (059 part 2) talks 56 s before
/// its first line and its first block (both at 56.34 s); class 2 (058)
/// 3 s; 061 is on another chapter's tape, its part here from 600 s; 057
/// isn't aligned on the chapter.
final _data = ChapterAlignments(
  chapter: 'chapter_10',
  lectures: [
    _lecture('058', 0),
    _lecture('059', 0),
    _lecture('061', 600),
    _lecture('nostart', null),
  ],
  lines: [
    ChapterAlignmentsLine(
      lineId: 'aaaaaaaa',
      refs: const [
        ChapterAlignmentsRef(
          lecture: 1,
          startSeconds: 56.34,
          endSeconds: 70,
          confidence: 1,
        ),
      ],
    ),
  ],
);

void main() {
  final guide = _guide([
    [_a('057', 0)],
    [_a('058', 3)],
    [_a('058', 40)],
    [_a('059', 59.04), _a('059', 300)],
    [_a('059', 56.34)],
    [_a('061', 640)],
    [_a('nostart', 90)],
  ]);
  final timelines = <String, BlockTimeline>{};
  BlockTimeline timelineOf(String id) =>
      timelines.putIfAbsent(id, () => BlockTimeline(guide, id));

  test('a play is the first of a class here at or before its first block', () {
    expect(isFirstInGuide(timelineOf('059'), 56.34), isTrue);
    // A phrase said before it, too.
    expect(isFirstInGuide(timelineOf('059'), 20), isTrue);
    expect(isFirstInGuide(timelineOf('059'), 59.04), isFalse);
    expect(isFirstInGuide(timelineOf('058'), 3), isTrue);
    expect(isFirstInGuide(timelineOf('058'), 40), isFalse);
    // A class with no block here.
    expect(isFirstInGuide(timelineOf('none'), 0), isFalse);
  });

  test('the classes that talk 15 s or more before their first block here '
      'get its start, by that block', () {
    expect(guideClassStarts(guide, _data, timelineOf), {
      // 059's first block is block 4 (56.34 s), not block 3 (59.04 s).
      4: const ClassStart(
        lectureId: '059',
        start: Duration.zero,
        earlier: Duration(milliseconds: 56340),
      ),
      // Its part on this chapter, 40 s before its first block here.
      5: const ClassStart(
        lectureId: '061',
        start: Duration(seconds: 600),
        earlier: Duration(seconds: 40),
      ),
    });
  });

  test('two classes first on one block: the playing one keeps it', () {
    final shared = _guide([
      [_a('058', 30), _a('059', 70)],
    ]);
    BlockTimeline of(String id) => BlockTimeline(shared, id);
    expect(guideClassStarts(shared, _data, of).values.single.lectureId, '058');
    expect(
      guideClassStarts(
        shared,
        _data,
        of,
        playing: '059',
      ).values.single.lectureId,
      '059',
    );
  });
}
