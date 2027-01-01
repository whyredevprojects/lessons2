import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:emunas/src/chapter_topics_source.dart';
import 'package:emunas/src/emunas_audio.dart';
import 'package:emunas/src/emunas_content_data_source.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';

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
  final source = EmunasContentDataSource(catalog, words: englishWords);

  test('the home page has the groups as home tiles that open tags', () async {
    final home = await source.getHomeData();
    expect(home.topLevelItems.map((i) => i.target), const [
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
    expect(
      parts.map((l) => l.title.replaceAll(RegExp('[\u2066-\u2069]'), '')),
      ['s · Part 1', 's · Part 2'],
    );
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

  test(
    'autoplay from a part played without its series goes on the same way',
    () async {
      final next = NextLectureFinder(source);
      final first = await source.getLecture('s-1');
      expect(first.parentId, 'seudah');
      final (second, series) = (await next.findNext(first))!;
      expect((second.id, series), ('s-2', 'seudah'));
      expect((await next.findNext(second))?.$1.id, 'p1');
    },
  );

  test('the original plays unless the improved version is chosen', () async {
    final both = await source.getLecture('t1');
    expect(both.playableMedia!.url, 'https://media.example/t1.mp3');
    expect(
      both.mediaFor(improvedAudioId)!.url,
      'https://media.example/fixed/t1.mp3',
    );
    final one = await source.getLecture('t2');
    expect(one.mediaFor(improvedAudioId)!.url, 'https://media.example/t2.mp3');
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

  group('two languages', () {
    final both = EmunasCatalog(
      buildId: 'test',
      dataSha: null,
      languages: catalog.languages,
      aiLabel: catalog.aiLabel,
      areas: [
        ...sampleCatalog([
          sampleGroup('en-zmanim', [
            sampleGroup('en-purim', [sampleClass('e1')]),
            sampleGroup('en-pesach', [sampleClass('e2')]),
          ]),
          sampleGroup('tanya-en', kind: EmunasGroupKind.series, [
            sampleClass('e3'),
          ]),
        ]).areas,
        ...sampleCatalog(area: 'yi', [
          sampleGroup('yi-zmanim', [
            sampleGroup('yi-purim', [sampleClass('y1', language: 'yi')]),
            sampleGroup('yi-adar', [sampleClass('y2', language: 'yi')]),
            sampleGroup('yi-pesach', [sampleClass('y3', language: 'yi')]),
          ]),
          sampleGroup('avos-yi', kind: EmunasGroupKind.series, [
            sampleClass('y4', language: 'yi'),
          ]),
          sampleGroup('tanya-yi', kind: EmunasGroupKind.series, [
            sampleClass('y5', language: 'yi'),
          ]),
        ]).areas,
      ],
    );
    EmunasContentDataSource shown({Set<String> hidden = const {}}) =>
        EmunasContentDataSource(both, words: englishWords, hidden: hidden);
    Future<List<String>> home(ContentDataSource s) async => [
      for (final i in (await s.getHomeData()).topLevelItems)
        (i.target as NavigationTagTarget).tagId,
    ];
    Future<List<String>> under(ContentDataSource s, String id) async => [
      for (final c in await s.getChildren(UserTarget.navigationTag(id)))
        switch (c) {
          SubTagChild(:final tag) => tag.id,
          LectureChild(:final lecture) => lecture.id,
          SeriesChild(:final series) => series.id,
          MetaTagChild() => '',
        },
    ];

    test('a folder of both is one, a series of both stays two', () async {
      final s = shown();
      expect(await home(s), ['en-zmanim', 'avos-yi', 'tanya-en', 'tanya-yi']);
      expect(await under(s, 'en-zmanim'), ['en-purim', 'yi-adar', 'en-pesach']);
      expect(await under(s, 'en-purim'), ['e1', 'y1']);
      expect((await s.getLecture('y1')).subtitle, contains('Yiddish'));
    });

    test("a folder saved under the other language's id still opens", () async {
      final s = shown();
      expect(await under(s, 'yi-purim'), ['e1', 'y1']);
      expect((await s.getNavigationTag('yi-purim')).parentId, 'en-zmanim');
    });

    test('a hidden language is not listed, and still opens', () async {
      final s = shown(hidden: {'en'});
      expect(await home(s), ['yi-zmanim', 'avos-yi', 'tanya-yi']);
      expect(await under(s, 'yi-purim'), ['y1']);
      expect((await s.getLecture('y1')).subtitle, isNull);
      expect(await under(s, 'en-purim'), ['e1']);
    });
  });
}
