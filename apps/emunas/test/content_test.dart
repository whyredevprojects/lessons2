import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:emunas/src/chapter_topics_source.dart';
import 'package:emunas/src/emunas_audio.dart';
import 'package:emunas/src/emunas_content_data_source.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/sample_catalog.dart';

void main() {
  final catalog = sampleCatalog([
    sampleGroup('tanya', kind: EmunasGroupKind.series, [
      sampleClass('t1', improvedAudioUrl: 'https://media.example/fixed/t1.mp3'),
      sampleClass('t2'),
    ]),
    sampleGroup('purim', [
      sampleGroup('seudah', kind: EmunasGroupKind.parts, [
        sampleClass('s-1', shiurId: 's', part: (number: 1, of: 2)),
        sampleClass('s-2', shiurId: 's', part: (number: 2, of: 2)),
      ]),
      sampleClass('p1'),
    ]),
  ]);
  final source = EmunasContentDataSource(catalog);

  test('an area lists its groups as home tiles that open tags', () async {
    final area = (await source.getHomeData()).areas.single;
    expect(area.id, 'en');
    expect(area.topLevelItems.map((i) => i.target), const [
      TopLevelTarget.navigationTag('tanya'),
      TopLevelTarget.navigationTag('purim'),
    ]);
    final tanya = await source.getChildren(
      const UserTarget.navigationTag('tanya'),
    );
    expect(tanya.map((c) => c.title), ['t1', 't2']);
  });

  test('a shiur in parts is a series', () async {
    final children = await source.getChildren(
      const UserTarget.navigationTag('purim'),
    );
    expect(children.first, isA<SeriesChild>());
    expect(children.first.title, 's');
    final parts = await source.getSeriesLectures('seudah');
    expect(parts.map((l) => l.title), ['s · Part 1', 's · Part 2']);
  });

  test('autoplay goes on through the parts, then past them', () async {
    final next = NextLectureFinder(source);
    final (second, series) = (await next.findNext(
      await source.getLecture('s-1'),
      seriesId: 'seudah',
    ))!;
    expect((second.id, series), ('s-2', 'seudah'));
    final (after, _) = (await next.findNext(second, seriesId: series))!;
    expect(after.id, 'p1');
  });

  test('the original plays unless the improved version is chosen', () async {
    final both = await source.getLecture('t1');
    expect(both.playableMedia!.url, 'https://media.example/t1.mp3');
    expect(
      both.mediaFor(improvedAudio.id)!.url,
      'https://media.example/fixed/t1.mp3',
    );
    final one = await source.getLecture('t2');
    expect(one.mediaFor(improvedAudio.id)!.url, 'https://media.example/t2.mp3');
  });

  test('chapters become topics, marked as made by AI', () async {
    final topics = await ChapterTopicsSource(
      catalog,
      loadNotes: (id) async => ClassNotes(
        classId: id,
        shiurId: id,
        abstract: const Localized({'en': 'a'}),
        keyPoints: const [],
        chapters: const [
          NoteChapter(
            title: Localized({'en': 'Opening'}),
            summary: Localized({'en': ''}),
            start: Duration.zero,
            end: Duration(minutes: 10),
          ),
        ],
        writeup: const Localized({}),
        questions: const [],
        stories: const [],
        insights: const [],
        takeaways: const [],
        sources: const [],
      ),
    ).topicsFor('t1');
    expect(topics!.topics.single.title, 'Opening');
    expect(topics.note, 'Made by AI');
  });
}
