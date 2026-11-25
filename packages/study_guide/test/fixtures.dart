import 'dart:io';

import 'package:study_guide/study_guide.dart';

/// markel-advanced's chapter 9 guide as the sections repo exports it,
/// trimmed by `tool/trim_fixture.dart` to four sections, ten blocks and two
/// classes (the second from the recap on).
String chapter09Json() =>
    File('test/fixtures/chapter_09.json').readAsStringSync();

/// The advanced series' index (`/data/v1/study/index-advanced.json`), as
/// it is: markel-advanced only.
String advancedIndexJson() =>
    File('test/fixtures/advanced_index.json').readAsStringSync();

/// The public edition's index (`/data/v1/study/index.json`), as it is: the
/// series whose teacher allowed publication (walters-original) only.
String publicIndexJson() =>
    File('test/fixtures/public_index.json').readAsStringSync();

StudyGuide chapter09() => parseStudyGuide(chapter09Json());

/// Both indexes as the reader reads them once the advanced series are
/// unlocked and on: the public series, then the advanced.
StudyIndex index() => StudyTiers(
  public: parseStudyIndex(publicIndexJson()),
  advanced: parseStudyIndex(advancedIndexJson()),
).indexFor(withAdvanced: true)!;

/// markel-advanced, the series of [chapter09], in [idx].
StudyIndexSeries markelOf(StudyIndex idx) =>
    idx.series.singleWhere((s) => s.id == 'markel-advanced');

const class058 = '058 Tape014-Side2-Ch9.mp3';
const class059 = '059 Tape015-Side1-Ch9.mp3';

/// [series]' index entry for [chapterKey].
StudyIndexChapter chapterOf(StudyIndexSeries series, String chapterKey) =>
    series.chapters.singleWhere((c) => c.chapter == chapterKey);
