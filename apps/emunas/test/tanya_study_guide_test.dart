import 'dart:io';

import 'package:emunas/src/tanya_chapters.dart';
import 'package:emunas/src/tanya_study_guide.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter/painting.dart' show TextDirection;
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:study_guide/study_guide.dart';

import 'support/package_root.dart';

/// The guides made from the notes and timings of `emunas_snapshot`.
void main() {
  final data = packageRoot('emunas_snapshot').resolve('data/v1/');
  final catalog = parseCatalog(
    File.fromUri(data.resolve('catalog.json.gzip')).readAsBytesSync(),
  );
  final timings = parseTanyaTimings(
    File.fromUri(data.resolve('tanya-timings.json.gzip')).readAsBytesSync(),
  );
  Future<ClassNotes> notes(String id) async => parseClassNotes(
    File.fromUri(data.resolve('notes/$id.json.gzip')).readAsBytesSync(),
  );
  final guides = TanyaStudyGuides(catalog, timings, loadNotes: notes);
  final own = guides.source(languageOf: (own) => own, words: englishWords);

  Future<StudyGuide> guide(String path, {String? language}) async =>
      (await guides
          .source(languageOf: (own) => language ?? own, words: englishWords)
          .chapter(path))!;

  final noted = catalog.classes.where(
    (c) => c.id.contains('-tanya-') && c.hasNotes,
  );

  test('every class with notes has a guide on the chapter it opens', () async {
    final index = (await own.index())!;
    final listed = {
      for (final s in index.series)
        for (final c in s.chapters)
          for (final l in c.lectures) (l.id, c.chapter),
    };
    final opens = tanyaChapters(catalog);
    expect(noted, isNotEmpty);
    for (final c in noted) {
      expect(listed, contains((c.id, opens[c.id])), reason: c.id);
    }
  });

  test('the whole write-up of every class is in the guides, once', () async {
    final said = <String, List<String>>{};
    for (final series in (await own.index())!.series) {
      for (final chapter in series.chapters) {
        final read = await guide(chapter.path);
        for (final b in read.blocks) {
          if (b.kind != StudyGuideBlockKind.explanation) continue;
          (said[b.main!.lecture] ??= []).add(b.text);
        }
      }
    }
    for (final c in noted) {
      final written = (await notes(c.id)).writeup.byLanguage[c.language]!;
      expect(
        said[c.id],
        unorderedEquals([
          for (final block in written)
            for (final p in block.paragraphs) p.text,
        ]),
        reason: c.id,
      );
    }
  });

  test('a passage has the lines read while it is explained', () async {
    const id = 'yi-tanya-1-28';
    final read = await guide('tanya-yi/chapter-12');
    final passages = [
      for (final s in read.sections)
        for (final p in s.passages)
          if (p.blocks.first.main!.lecture == id) p,
    ];
    expect(passages.length, greaterThan(1));
    expect(
      {for (final p in passages) ...p.lines},
      {
        for (final r in timings.classes[id]!)
          if (TanyaChapters.keys[r.chapter] == 'chapter-12') r.lineId,
      },
    );
  });

  test(
    'a class that goes on to the next chapter is split between them',
    () async {
      const id = 'yi-tanya-1-30';
      final yiddish = (await own.index())!.series.singleWhere(
        (s) => s.id == 'tanya-yi',
      );
      StudyIndexLecture at(String key) => yiddish.chapters
          .singleWhere((c) => c.chapter == key)
          .lectures
          .singleWhere((l) => l.id == id);
      expect(at('chapter-13').continuesIn, 'chapter-14');
      expect(at('chapter-14').continuesIn, isNull);
      expect(at('chapter-13').end, at('chapter-14').start);
    },
  );

  test('a class without timings is split where the data says it starts each '
      'chapter', () async {
    const id = 'yi-tanya-2-01';
    const start = Duration(minutes: 10, seconds: 32);
    expect(timings.classes[id], isNull);
    final guides = TanyaStudyGuides(
      catalog,
      const TanyaTimings(
        {},
        starts: {
          id: [
            TanyaChapterStart(chapter: 0, start: Duration(minutes: 5)),
            TanyaChapterStart(chapter: 18, start: start),
          ],
        },
      ),
      loadNotes: notes,
    ).source(languageOf: (own) => own, words: englishWords);
    Future<Iterable<double>> said(String key) async => [
      for (final b in (await guides.chapter('tanya-yi/$key'))!.blocks)
        if (b.main!.lecture == id) b.main!.start!,
    ];
    final foreword = await said('foreword');
    final later = await said('chapter-18');
    expect(foreword.length + later.length, greaterThan(5));
    // What is said before the title page leads up to it.
    expect(foreword.first, lessThan(300));
    expect(foreword, everyElement(lessThan(start.inSeconds)));
    expect(later, isNotEmpty);
    expect(later, everyElement(greaterThanOrEqualTo(start.inSeconds)));
  });

  test('a line quoted from another chapter does not split the class', () async {
    final yiddish = (await own.index())!.series.singleWhere(
      (s) => s.id == 'tanya-yi',
    );
    expect(
      [
        for (final c in yiddish.chapters)
          if (c.lectureIndex('yi-tanya-1-27') != null) c.chapter,
      ],
      ['chapter-11', 'chapter-12'],
    );
  });

  test("a guide is in the series' language unless another is picked", () async {
    final yiddish = await guide('tanya-yi/chapter-12');
    final english = await guide('tanya-yi/chapter-12', language: 'en');
    for (final (guide, direction) in [
      (yiddish, TextDirection.rtl),
      (english, TextDirection.ltr),
    ]) {
      expect(guideTextDirection(guide.overview), direction);
      expect(guideTextDirection(guide.blocks.first.text), direction);
    }
    expect(english.blocks.length, yiddish.blocks.length);
  });
}
