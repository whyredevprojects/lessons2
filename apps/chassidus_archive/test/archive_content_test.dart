import 'package:app_core/app_core_testing.dart';
import 'package:chassidus_archive/src/archive_content.dart';
import 'package:chassidus_archive/src/catalog_index.dart';
import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';

import 'support/sample_archive.dart';

void main() {
  final index = CatalogIndex(sampleCatalog());
  ArchiveContent source([
    Set<SpokenLanguage> languages = const {...SpokenLanguage.values},
    PagesSeen? seen,
    AppLocalizations? words,
  ]) => ArchiveContent(
    index,
    seen ?? PagesSeen(),
    words: words ?? englishWords,
    hidden: {
      for (final l in SpokenLanguage.values)
        if (!languages.contains(l)) l.code,
    },
  );

  // Without the invisible direction marks.
  String plain(String s) => s.replaceAll(RegExp('[\u2066-\u2069]'), '');

  Future<List<String>> list(ArchiveContent source, String id) async => [
    for (final c in await source.getChildren(UserTarget.navigationTag(id)))
      switch (c) {
        SubTagChild(:final tag) => plain('${tag.title}: ${tag.description}'),
        LectureChild(:final lecture) => lecture.id,
        SeriesChild(:final series) =>
          '${series.id} (${series.lectureRefs.length})',
        MetaTagChild() => '',
      },
  ];

  test('the Rebbe is on the home page, and not among the speakers', () async {
    final home = await source().getHomeData();
    expect(home.topLevelItems.first.title, 'The Rebbe');
    expect(await list(source(), 'speakers'), ['2 more speakers: 6 classes']);
    expect(await list(source(), 'speakers~@few'), [
      'Reb A: 4 classes',
      'Reb B: 2 classes',
    ]);
  });

  test('in Hebrew the folders have their Hebrew names', () async {
    final s = source(
      {...SpokenLanguage.values},
      null,
      lookupAppLocalizations(InterfaceLanguage.hebrew.locale),
    );
    expect(await list(s, 'speakers'), ['עוד 2 מגידי שיעור: 6 שיעורים']);
    // A name with no Hebrew keeps its English.
    expect((await s.getNavigationTag('sp.1')).title, 'Reb A');
    expect((await s.getLecture('en1')).subtitle, contains('אנגלית'));
  });

  test('only the languages chosen are listed, and what has none', () async {
    final english = source({SpokenLanguage.english});
    expect(await list(english, 'sp.1'), ['s-en (2)']);
    // A speaker of one class is apart from those of a few, and back from him
    // goes to where he is listed.
    expect(await list(english, 'speakers'), [
      '1 more speaker: 2 classes',
      '1 speaker with one class: 1 class',
    ]);
    expect(await list(english, 'speakers~@few'), ['Reb A: 2 classes']);
    expect(await list(english, 'speakers~@one'), ['Reb B: 1 class']);
    expect((await english.getNavigationTag('sp.1')).parentId, 'speakers~@few');
    expect((await english.getNavigationTag('sp.2')).parentId, 'speakers~@one');
    expect(await list(english, 'sp.2'), ['niggun']);
    final two = source({SpokenLanguage.english, SpokenLanguage.hebrew});
    expect(await list(two, 'sec:tanya:1'), ['en1', 'he1']);
  });

  test('all the classes under a page, once, a series\' together', () {
    List<String> under(ArchiveContent source, UserTarget page) => [
      for (final c in source.classesUnder(page)) c.id,
    ];
    const tanya = UserTarget.navigationTag('work:tanya');
    expect(under(source(), tanya), ['en1', 'en2', 'yi1', 'yi2', 'he1']);
    expect(under(source({SpokenLanguage.english}), tanya), ['en1', 'en2']);
    expect(under(source(), const UserTarget.series('s-old')), ['en1', 'en2']);
    expect(source().classesUnder(const UserTarget.lecture('he1')), [
      (id: 'he1', seconds: 600),
    ]);
  });

  test('what is opened by itself is found in any language', () async {
    final hebrew = source({SpokenLanguage.hebrew});
    expect((await hebrew.getLecture('yi1')).title, 'yi1');
    expect((await hebrew.getSeries('s-yi')).lectureRefs, ['yi1', 'yi2']);
    expect(await list(hebrew, 'cal:03-19'), ['farbrengen']);
  });

  test('a class is under the page it was last listed on', () async {
    final s = source();
    expect((await s.getLecture('en1')).parentId, 's-en');
    await list(s, 'sec:tanya:1');
    expect((await s.getLecture('en1')).parentId, 'sec:tanya:1');
    final up = await s.getNavigationTag('sec:tanya:1');
    expect(up.parentId, 'work:tanya');
  });

  test('autoplay goes on along the list the class was opened from', () async {
    final s = source({SpokenLanguage.english, SpokenLanguage.hebrew});
    final listed = await s.getChildren(
      const UserTarget.navigationTag('sec:tanya:1'),
    );
    final first = (listed.first as LectureChild).lecture;
    final (next, _) = (await NextLectureFinder(s).findNext(first))!;
    expect(next.id, 'he1');
  });

  test('a class links to its page at its source', () async {
    final resource = (await source().getLecture('he1')).resources.single;
    expect(resource.url, 'https://source.example/he1');
    expect(resource.title, contains('source.example'));
  });

  test('a class with no page at its source has no link', () async {
    final s = ArchiveContent(
      CatalogIndex(roundsCatalog([1])),
      PagesSeen(),
      words: englishWords,
    );
    expect((await s.getLecture('a0')).resources, isEmpty);
  });

  group('a chapter taught more than once', () {
    ArchiveContent taught(List<int> rounds, {bool oneSeries = false}) =>
        ArchiveContent(
          CatalogIndex(roundsCatalog(rounds, oneSeries: oneSeries)),
          PagesSeen(),
          words: englishWords,
        );

    test('is a plain list when it is short', () async {
      expect(await list(taught([1, 1, 2]), 'sp.1~sec:1'), ['a0', 'a1', 'a2']);
    });

    test(
      'is a line for each time when it is long, one class as itself',
      () async {
        final s = taught([2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 3]);
        expect(await list(s, 'sp.1~sec:1'), [
          'Series 1: 5 classes',
          'Series 2: 5 classes',
          'a10',
        ]);
        expect(await list(s, 'sp.1~sec:1~@round.r1'), [
          for (var i = 5; i < 10; i++) 'a$i',
        ]);
        final round = await s.getNavigationTag('sp.1~sec:1~@round.r1');
        expect((round.title, round.parentId), ('Series 1', 'sp.1~sec:1'));
        expect(
          s.getNavigationTag('sp.1~sec:1~@round.r9'),
          throwsA(isA<ContentNotFoundException>()),
        );
      },
    );

    test('is so however short, when one series has them all', () async {
      expect(await list(taught([1, 1, 2], oneSeries: true), 'sp.1~sec:1'), [
        'Series 1: 2 classes',
        'a2',
      ]);
    });

    test('is one line on the page of all the speakers', () async {
      expect(await list(taught([1, 1, 2], oneSeries: true), 'sec:1'), [
        'Reb A: 3 classes',
      ]);
    });
  });

  test('what was saved under an id since retired is still found', () async {
    expect((await source().getLecture('en1-copy')).id, 'en1');
    expect((await source().getSeries('s-old')).id, 's-en');
    final classes = await source().getSeriesLectures('s-old');
    expect(classes.first.parentId, 's-en');
  });

  test('what the catalog does not have is not found', () {
    expect(source().getLecture('x'), throwsA(isA<ContentNotFoundException>()));
    expect(source().getSeries('x'), throwsA(isA<ContentNotFoundException>()));
    expect(
      source().getNavigationTag('sp.99'),
      throwsA(isA<ContentNotFoundException>()),
    );
  });

  group('autoplay from a class reached without its list', () {
    test(
      'a class of a series, played from its page, goes on in the series',
      () async {
        final s = source();
        final en1 = await s.getLecture('en1');
        expect(en1.parentId, 's-en');
        final found = await NextLectureFinder(s).findNext(en1);
        expect(found?.$1.id, 'en2');
        expect(found?.$2, 's-en');
      },
    );

    test(
      'the last class of a series goes on as it does from the series',
      () async {
        final s = source();
        final en2 = await s.getLecture('en2');
        final finder = NextLectureFinder(s);
        expect(
          (await finder.findNext(en2))?.$1.id,
          (await finder.findNext(en2, seriesId: 's-en'))?.$1.id,
        );
      },
    );

    test('a class found by search goes on where its page would', () async {
      final s = source();
      final found = s.lectureAt(index.rowOf('en1')!);
      expect(found.parentId, (await s.getLecture('en1')).parentId);
      expect((await NextLectureFinder(s).findNext(found))?.$1.id, 'en2');
    });
  });
}
