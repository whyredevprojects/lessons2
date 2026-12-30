import 'package:flutter_test/flutter_test.dart';
import 'package:study_guide/study_guide.dart';

import 'fixtures.dart';

void main() {
  final idx = index();
  GuideChoice choose({
    StudyIndex? index,
    bool loading = false,
    String chapter = 'chapter_09',
    String? loaded,
    bool readsChapter = false,
    String? teacher,
    bool anyTeacher = false,
  }) => chooseGuide(
    index: index,
    loading: loading,
    chapterKey: chapter,
    loadedLecture: loaded,
    loadedReadsChapter: readsChapter,
    seriesIds: [?teacher],
    anyTeacher: anyTeacher,
  );

  test('a class of a guided series: its guide, with it as the focus', () {
    final c = choose(index: idx, loaded: class059, readsChapter: true);
    expect(c, isA<GuideShown>());
    c as GuideShown;
    expect(c.playing, class059);
    expect(c.guide.entry.path, 'study/markel-advanced/chapter_09.json');
  });

  test('whatever the teacher: the playing class decides', () {
    final c = choose(
      index: idx,
      loaded: class058,
      readsChapter: true,
      teacher: '99',
    );
    expect((c as GuideShown).playing, class058);
  });

  test('another teacher\'s class on the chapter: no guide, even when the '
      'reader\'s teacher has one', () {
    final c = choose(
      index: idx,
      loaded: 'other.mp3',
      readsChapter: true,
      teacher: '37',
    );
    expect(c, isA<NoGuide>());
    expect((c as NoGuide).reason, NoGuideReason.playingHasNone);
  });

  test('any teacher: another\'s guide where the reader\'s teacher has none, '
      'but never over a class that reads the chapter', () {
    final first = idx.guidesOf('chapter_09').first;
    for (final teacher in [null, '99']) {
      expect(
        choose(index: idx, teacher: teacher, anyTeacher: true),
        GuideShown(first),
      );
    }
    final playing = choose(
      index: idx,
      loaded: 'other.mp3',
      readsChapter: true,
      anyTeacher: true,
    );
    expect((playing as NoGuide).reason, NoGuideReason.playingHasNone);
    final nowhere = choose(index: idx, chapter: 'none', anyTeacher: true);
    expect((nowhere as NoGuide).reason, NoGuideReason.none);
  });

  test('nothing playing here, the teacher has a guide: theirs, nothing '
      'playing in it', () {
    for (final loaded in [null, 'elsewhere.mp3']) {
      final c = choose(index: idx, loaded: loaded, teacher: '37');
      expect(c, GuideShown(idx.guidesOf('chapter_09').single));
    }
  });

  test('a guided class loaded, but on another chapter: the teacher rule', () {
    // 058 isn't listed on chapter 10.
    final c = choose(
      index: idx,
      chapter: 'chapter_10',
      loaded: class058,
      teacher: '37',
    );
    expect((c as GuideShown).playing, isNull);
  });

  test('a chapter two series teach: the playing class\'s series, else the '
      'teacher\'s', () {
    const walters = '08 - Chap- 10-2 Atzmus Ohr Ein Sof (M).mp3';
    final playing = choose(
      index: idx,
      chapter: 'chapter_10',
      loaded: walters,
      readsChapter: true,
      teacher: '37',
    );
    expect((playing as GuideShown).guide.series.id, 'walters-original');
    expect(playing.playing, walters);
    for (final (teacher, series) in [
      ('0', 'walters-original'),
      ('37', 'markel-advanced'),
    ]) {
      final c = choose(index: idx, chapter: 'chapter_10', teacher: teacher);
      expect((c as GuideShown).guide.series.id, series);
      expect(c.playing, isNull);
    }
  });

  test('nothing playing, the teacher has no guide: none, with the guided '
      'chapters', () {
    final c = choose(index: idx, teacher: '12');
    expect((c as NoGuide).reason, NoGuideReason.none);
    expect(c.guided.map((s) => s.id), ['walters-original', 'markel-advanced']);
    expect(
      choose(index: idx, chapter: 'chapter_20', teacher: '37'),
      isA<NoGuide>(),
    );
  });

  test('the index loading, or failed with nothing cached', () {
    expect(
      (choose(index: null, loading: true) as NoGuide).reason,
      NoGuideReason.loading,
    );
    expect(
      (choose(index: null, teacher: '37') as NoGuide).reason,
      NoGuideReason.unreachable,
    );
  });

  test('chapter ranges for the options\' note', () {
    final numbers = markelOf(idx).chapters
        .map((c) => c.chapter)
        .map(chapterNumber);
    expect(chapterRanges(numbers.nonNulls), '1–19');
    expect(chapterRanges([1, 2, 3, 4, 5, 9, 10]), '1–5, 9, 10');
    expect(chapterRanges([10, 1, 9]), '1, 9, 10');
    expect(chapterRanges([3, 4]), '3, 4');
    expect(chapterRanges([]), '');
    expect(chapterNumber('chapter_09'), 9);
    expect(chapterNumber('intro'), isNull);
  });
}
