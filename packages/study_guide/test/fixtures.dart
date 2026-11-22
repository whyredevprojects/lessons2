import 'dart:io';

import 'package:study_guide/study_guide.dart';

/// A guide trimmed by hand from markel-advanced's chapter 9 study file, in
/// the export's shape (phrases mapped to lines, audio as lecture, start and
/// end): four sections, ten blocks, two classes (the second from the recap
/// on).
String chapter09Json() =>
    File('test/fixtures/chapter_09.json').readAsStringSync();

/// An index listing it (and chapters 1 and 10), with entries the parser
/// leaves out.
String indexJson() => File('test/fixtures/index.json').readAsStringSync();

StudyChapter chapter09() => StudyChapter.parse(chapter09Json());

StudyIndex index() => StudyIndex.parse(indexJson());

const class058 = '058 Tape014-Side2-Ch9.mp3';
const class059 = '059 Tape015-Side1-Ch9.mp3';
