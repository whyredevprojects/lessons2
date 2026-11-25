import 'package:flutter_test/flutter_test.dart';
import 'package:study_guide/study_guide.dart';

import 'fixtures.dart';

/// A guide of one passage whose blocks are [audio], each block's entries.
StudyGuide _guide(List<List<StudyGuideAudio>> audio) => StudyGuide(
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

StudyGuideAudio _a(double start, double end, [String lecture = 'L']) =>
    StudyGuideAudio(lecture: lecture, start: start, end: end);

void main() {
  group('chapter 9, class 058', () {
    final t = BlockTimeline(chapter09(), class058);

    test('only that class\'s blocks, by start', () {
      expect(t.entries.map((e) => e.block), [0, 1, 2, 3, 4, 5, 6]);
      expect(t.end, 1772.7);
    });

    test('the intro: its first block, from its start', () {
      expect(t.currentAt(0), const BlockAt(0, 0));
      expect(t.currentAt(7.4), const BlockAt(0, 0));
    });

    test('inside a block: that block, with how far through', () {
      expect(t.currentAt(7.5), const BlockAt(0, 0));
      final mid = t.currentAt((268.8 + 338.32) / 2)!;
      expect(mid.block, 4);
      expect(mid.progress, closeTo(0.5, 1e-9));
    });

    test('a gap holds the last block started, fully played', () {
      // Between block 0 (to 59.22) and block 1 (from 160.5): in the
      // trimmed guide that stretch belongs to passages left out.
      expect(t.currentAt(100), const BlockAt(0, 1));
      expect(t.currentAt(197), const BlockAt(1, 1));
      // A long stretch with no block (338.32 to 1678.74 here).
      expect(t.currentAt(1000), const BlockAt(4, 1));
    });

    test('past its last block: none, and past', () {
      expect(t.currentAt(1772.69)!.block, 6);
      expect(t.currentAt(1772.7), isNull);
      expect(t.isPast(1772.7), isTrue);
      expect(t.isPast(1772.6), isFalse);
    });
  });

  test('the second class starts at the recap', () {
    final t = BlockTimeline(chapter09(), class059);
    expect(t.entries.map((e) => e.block), [7, 8, 9]);
    expect(t.currentAt(0), const BlockAt(7, 0));
    expect(t.currentAt(19), const BlockAt(7, 1));
    expect(t.currentAt(20)!.block, 8);
  });

  test('another class: an empty timeline, never current', () {
    final t = BlockTimeline(chapter09(), 'other.mp3');
    expect(t.isEmpty, isTrue);
    expect(t.currentAt(10), isNull);
    expect(t.isPast(10), isFalse);
  });

  test('a block said twice is current at both tellings', () {
    final t = BlockTimeline(
      _guide([
        [_a(0, 10), _a(50, 60)],
        [_a(10, 40)],
      ]),
      'L',
    );
    expect(t.currentAt(5)!.block, 0);
    expect(t.currentAt(20)!.block, 1);
    expect(t.currentAt(45), const BlockAt(1, 1));
    expect(t.currentAt(55), const BlockAt(0, 0.5));
    expect(t.currentAt(60), isNull);
  });

  test('blocks out of time order are found by time', () {
    final t = BlockTimeline(
      _guide([
        [_a(30, 40)],
        [_a(0, 10)],
        [_a(10, 30)],
      ]),
      'L',
    );
    expect(t.currentAt(0)!.block, 1);
    expect(t.currentAt(15)!.block, 2);
    expect(t.currentAt(35)!.block, 0);
  });

  test('where two blocks cover a moment, the first in document order wins', () {
    final t = BlockTimeline(
      _guide([
        [_a(20, 40)], // a recap placed first, out of place
        [_a(0, 100)],
        [_a(30, 50)],
      ]),
      'L',
    );
    expect(t.currentAt(10)!.block, 1);
    expect(t.currentAt(25)!.block, 0);
    expect(t.currentAt(35)!.block, 0);
    expect(t.currentAt(45)!.block, 1);
    expect(t.currentAt(70), BlockAt(1, 0.7));
  });

  test('entries without a start are left out; a missing end is a moment', () {
    final t = BlockTimeline(
      _guide([
        [const StudyGuideAudio(lecture: 'L', end: 5)],
        [const StudyGuideAudio(lecture: 'L', start: 10)],
        [_a(20, 30)],
      ]),
      'L',
    );
    expect(t.entries.map((e) => e.block), [1, 2]);
    expect(t.currentAt(10), const BlockAt(1, 1));
    expect(t.currentAt(15), const BlockAt(1, 1));
  });

  group('studyNowAt', () {
    // The export's chapter 9 entry, with class 059 reading on into chapter
    // 10 (it doesn't: chapter 9's classes end with it).
    final idx = parseStudyIndex(
      advancedIndexJson().replaceFirst(
        '"end":1264.79}',
        '"end":1264.79,"continuesIn":"chapter_10"}',
      ),
    );
    final entry = chapterOf(markelOf(idx), 'chapter_09');
    final guide = chapter09();

    test('the block, then past the end where the class reads on', () {
      final t = BlockTimeline(guide, class059);
      expect(studyNowAt(t, entry, 30), const StudyNow(block: 8));
      expect(
        studyNowAt(t, entry, 200),
        const StudyNow(continuesIn: 'chapter_10'),
      );
    });

    test('past the end of a class that reads on nowhere', () {
      final t = BlockTimeline(guide, class058);
      expect(studyNowAt(t, entry, 1800), const StudyNow());
    });

    test('a class with no block here: null', () {
      expect(studyNowAt(BlockTimeline(guide, 'x'), entry, 1), isNull);
    });
  });

  test('phrases on the followed lines', () {
    final passages = chapter09().sections.first.passages;
    // A line of several phrases, and lines a phrase shares with another.
    final phrases = passages[1].phraseList;
    expect(phrasesOnLines(phrases, {'jsfqslxf'}), {2, 3, 4, 5});
    expect(phrasesOnLines(phrases, {'7l6qoalr', '4g45z7rj'}), {0, 1, 6, 7});
    // A phrase over two lines is on either.
    expect(phrasesOnLines(passages[0].phraseList, {'mhpqr22q'}), {0});
    expect(phrasesOnLines(passages[0].phraseList, {'nhop5aai'}), {1});
    expect(phrasesOnLines(phrases, const {}), isEmpty);
    expect(phrasesOnLines(phrases, {'zzzzzzzz'}), isEmpty);
  });
}
