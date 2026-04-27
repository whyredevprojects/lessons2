import 'package:app_shell/src/playback/next_lecture_finder.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NextLectureFinder', () {
    test('in-series, has next lecture', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecS1a'),
        const [
          UserTarget.navigationTag('root'),
          UserTarget.navigationTag('tagA'),
          UserTarget.series('seriesS1'),
        ],
      );

      expect(next?.id, 'lecS1b');
    });

    test('in-series, last → next sibling is sub-tag, descend', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecS1b'),
        const [
          UserTarget.navigationTag('root'),
          UserTarget.navigationTag('tagA'),
          UserTarget.series('seriesS1'),
        ],
      );

      expect(next?.id, 'lecAsub1');
    });

    test('in-series, last → next sibling is bare lecture', () async {
      final source = _Fixture.bareLectureAfterSeries();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecS1b'),
        const [
          UserTarget.navigationTag('tagA'),
          UserTarget.series('seriesS1'),
        ],
      );

      expect(next?.id, 'lecAfterSeries');
    });

    test('in-series, last → next sibling is another series', () async {
      final source = _Fixture.seriesAfterSeries();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecS1b'),
        const [
          UserTarget.navigationTag('tagA'),
          UserTarget.series('seriesS1'),
        ],
      );

      expect(next?.id, 'lecS2a');
    });

    test('direct lecture under nav tag, descends into next series', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecA1'),
        const [
          UserTarget.navigationTag('root'),
          UserTarget.navigationTag('tagA'),
        ],
      );

      expect(next?.id, 'lecS1a');
    });

    test('end of branch, pop to outer parent and continue', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecAsub1'),
        const [
          UserTarget.navigationTag('root'),
          UserTarget.navigationTag('tagA'),
          UserTarget.navigationTag('tagAsub'),
        ],
      );

      expect(next?.id, 'lecS2a');
    });

    test('after second pop, reaches lecRoot1', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecS2a'),
        const [
          UserTarget.navigationTag('root'),
          UserTarget.navigationTag('tagB'),
          UserTarget.series('seriesS2'),
        ],
      );

      expect(next?.id, 'lecRoot1');
    });

    test('end of everything returns null', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecRoot1'),
        const [UserTarget.navigationTag('root')],
      );

      expect(next, isNull);
    });

    test('empty breadcrumbs returns null', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecA1'),
        const [],
      );

      expect(next, isNull);
    });

    test('breadcrumb out of sync returns null gracefully', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        const Lecture(id: 'unknown', title: 'X', durationSeconds: 0),
        const [
          UserTarget.navigationTag('root'),
          UserTarget.navigationTag('tagA'),
        ],
      );

      expect(next, isNull);
    });

    test('meta-tag parent, in-list next', () async {
      final source = _Fixture.metaTag();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecMeta1'),
        const [UserTarget.metaTag('metaSpeaker')],
      );

      expect(next?.id, 'lecMeta2');
    });

    test('meta-tag parent, end of meta list returns null', () async {
      final source = _Fixture.metaTag();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecMeta4'),
        const [UserTarget.metaTag('metaSpeaker')],
      );

      expect(next, isNull);
    });

    test('cycle defence: pure tag cycle terminates with null', () async {
      final source = _Fixture.cyclic();
      final finder = NextLectureFinder(source);

      final result = await finder
          .findNext(
            source.lecture('lecCyc1'),
            const [
              UserTarget.navigationTag('root'),
              UserTarget.navigationTag('tagA'),
            ],
          )
          .timeout(const Duration(seconds: 2));

      expect(result, isNull);
    });

    test('empty series in path is skipped', () async {
      final source = _Fixture.emptySeriesInPath();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecBefore'),
        const [UserTarget.navigationTag('tagA')],
      );

      expect(next?.id, 'lecAfter');
    });

    test('returns next lecture even when its representations are empty',
        () async {
      // Documents the contract: NextLectureFinder does not filter by
      // playability. PlaybackNotifier._maybeAutoplayNext aborts autoplay
      // when the returned lecture has no representations rather than
      // skipping forward to a later lecture in the trail.
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecS1a'),
        const [
          UserTarget.navigationTag('root'),
          UserTarget.navigationTag('tagA'),
          UserTarget.series('seriesS1'),
        ],
      );

      expect(next?.id, 'lecS1b');
      expect(next!.representations, isEmpty);
    });

    test('empty sub-tag in path is skipped', () async {
      final source = _Fixture.emptySubTagInPath();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecBefore'),
        const [UserTarget.navigationTag('tagA')],
      );

      expect(next?.id, 'lecAfter');
    });
  });
}

class _Fixture implements ContentDataSource {
  final Map<String, Lecture> _lectures;
  final Map<String, Series> _series;
  final Map<String, List<NavigationChild>> _navChildren;
  final Map<String, List<NavigationChild>> _metaChildren;
  final Map<String, List<String>> _seriesLectures;

  _Fixture._({
    required Map<String, Lecture> lectures,
    required Map<String, Series> series,
    required Map<String, List<NavigationChild>> navChildren,
    required Map<String, List<NavigationChild>> metaChildren,
    required Map<String, List<String>> seriesLectures,
  })  : _lectures = lectures,
        _series = series,
        _navChildren = navChildren,
        _metaChildren = metaChildren,
        _seriesLectures = seriesLectures;

  Lecture lecture(String id) => _lectures[id]!;

  factory _Fixture.standard() {
    Lecture lec(String id) =>
        Lecture(id: id, title: id, durationSeconds: 1000);

    final lectures = <String, Lecture>{
      'lecA1': lec('lecA1'),
      'lecS1a': lec('lecS1a'),
      'lecS1b': lec('lecS1b'),
      'lecAsub1': lec('lecAsub1'),
      'lecS2a': lec('lecS2a'),
      'lecRoot1': lec('lecRoot1'),
    };

    final series = <String, Series>{
      'seriesS1': const Series(
        id: 'seriesS1',
        title: 'S1',
        lectureRefs: ['lecS1a', 'lecS1b'],
      ),
      'seriesS2': const Series(
        id: 'seriesS2',
        title: 'S2',
        lectureRefs: ['lecS2a'],
      ),
    };

    final tagA = const NavigationTag(id: 'tagA', title: 'A');
    final tagAsub = const NavigationTag(id: 'tagAsub', title: 'Asub');
    final tagB = const NavigationTag(id: 'tagB', title: 'B');

    final navChildren = <String, List<NavigationChild>>{
      'root': [
        NavigationChild.subTag(tagA),
        NavigationChild.subTag(tagB),
        NavigationChild.lecture(lectures['lecRoot1']!),
      ],
      'tagA': [
        NavigationChild.lecture(lectures['lecA1']!),
        NavigationChild.series(series['seriesS1']!),
        NavigationChild.subTag(tagAsub),
      ],
      'tagAsub': [
        NavigationChild.lecture(lectures['lecAsub1']!),
      ],
      'tagB': [
        NavigationChild.series(series['seriesS2']!),
      ],
    };

    return _Fixture._(
      lectures: lectures,
      series: series,
      navChildren: navChildren,
      metaChildren: const {},
      seriesLectures: {
        'seriesS1': ['lecS1a', 'lecS1b'],
        'seriesS2': ['lecS2a'],
      },
    );
  }

  factory _Fixture.bareLectureAfterSeries() {
    Lecture lec(String id) =>
        Lecture(id: id, title: id, durationSeconds: 1000);

    final lectures = <String, Lecture>{
      'lecS1a': lec('lecS1a'),
      'lecS1b': lec('lecS1b'),
      'lecAfterSeries': lec('lecAfterSeries'),
    };

    final series = <String, Series>{
      'seriesS1': const Series(
        id: 'seriesS1',
        title: 'S1',
        lectureRefs: ['lecS1a', 'lecS1b'],
      ),
    };

    return _Fixture._(
      lectures: lectures,
      series: series,
      navChildren: {
        'tagA': [
          NavigationChild.series(series['seriesS1']!),
          NavigationChild.lecture(lectures['lecAfterSeries']!),
        ],
      },
      metaChildren: const {},
      seriesLectures: {
        'seriesS1': ['lecS1a', 'lecS1b'],
      },
    );
  }

  factory _Fixture.seriesAfterSeries() {
    Lecture lec(String id) =>
        Lecture(id: id, title: id, durationSeconds: 1000);

    final lectures = <String, Lecture>{
      'lecS1a': lec('lecS1a'),
      'lecS1b': lec('lecS1b'),
      'lecS2a': lec('lecS2a'),
    };

    final series = <String, Series>{
      'seriesS1': const Series(
        id: 'seriesS1',
        title: 'S1',
        lectureRefs: ['lecS1a', 'lecS1b'],
      ),
      'seriesS2': const Series(
        id: 'seriesS2',
        title: 'S2',
        lectureRefs: ['lecS2a'],
      ),
    };

    return _Fixture._(
      lectures: lectures,
      series: series,
      navChildren: {
        'tagA': [
          NavigationChild.series(series['seriesS1']!),
          NavigationChild.series(series['seriesS2']!),
        ],
      },
      metaChildren: const {},
      seriesLectures: {
        'seriesS1': ['lecS1a', 'lecS1b'],
        'seriesS2': ['lecS2a'],
      },
    );
  }

  factory _Fixture.metaTag() {
    Lecture lec(String id) =>
        Lecture(id: id, title: id, durationSeconds: 1000);

    final lectures = <String, Lecture>{
      'lecMeta1': lec('lecMeta1'),
      'lecMeta2': lec('lecMeta2'),
      'lecMeta3': lec('lecMeta3'),
      'lecMeta4': lec('lecMeta4'),
    };

    final series = <String, Series>{
      'seriesMeta': const Series(
        id: 'seriesMeta',
        title: 'SM',
        lectureRefs: ['lecMeta2', 'lecMeta3'],
      ),
    };

    return _Fixture._(
      lectures: lectures,
      series: series,
      navChildren: const {},
      metaChildren: {
        'metaSpeaker': [
          NavigationChild.lecture(lectures['lecMeta1']!),
          NavigationChild.series(series['seriesMeta']!),
          NavigationChild.lecture(lectures['lecMeta4']!),
        ],
      },
      seriesLectures: {
        'seriesMeta': ['lecMeta2', 'lecMeta3'],
      },
    );
  }

  factory _Fixture.cyclic() {
    Lecture lec(String id) =>
        Lecture(id: id, title: id, durationSeconds: 1000);

    final lectures = <String, Lecture>{'lecCyc1': lec('lecCyc1')};
    final tagA = const NavigationTag(id: 'tagA', title: 'A');
    final tagB = const NavigationTag(id: 'tagB', title: 'B');
    final tagC = const NavigationTag(id: 'tagC', title: 'C');

    return _Fixture._(
      lectures: lectures,
      series: const {},
      navChildren: {
        'root': [
          NavigationChild.subTag(tagA),
        ],
        'tagA': [
          NavigationChild.lecture(lectures['lecCyc1']!),
          NavigationChild.subTag(tagB),
        ],
        'tagB': [
          NavigationChild.subTag(tagC),
        ],
        'tagC': [
          NavigationChild.subTag(tagB),
        ],
      },
      metaChildren: const {},
      seriesLectures: const {},
    );
  }

  factory _Fixture.emptySeriesInPath() {
    Lecture lec(String id) =>
        Lecture(id: id, title: id, durationSeconds: 1000);

    final lectures = <String, Lecture>{
      'lecBefore': lec('lecBefore'),
      'lecAfter': lec('lecAfter'),
    };

    final emptySeries = const Series(id: 'sEmpty', title: 'Empty');

    return _Fixture._(
      lectures: lectures,
      series: {'sEmpty': emptySeries},
      navChildren: {
        'tagA': [
          NavigationChild.lecture(lectures['lecBefore']!),
          NavigationChild.series(emptySeries),
          NavigationChild.lecture(lectures['lecAfter']!),
        ],
      },
      metaChildren: const {},
      seriesLectures: const {'sEmpty': []},
    );
  }

  factory _Fixture.emptySubTagInPath() {
    Lecture lec(String id) =>
        Lecture(id: id, title: id, durationSeconds: 1000);

    final lectures = <String, Lecture>{
      'lecBefore': lec('lecBefore'),
      'lecAfter': lec('lecAfter'),
    };
    final emptyTag = const NavigationTag(id: 'tagEmpty', title: 'Empty');

    return _Fixture._(
      lectures: lectures,
      series: const {},
      navChildren: {
        'tagA': [
          NavigationChild.lecture(lectures['lecBefore']!),
          NavigationChild.subTag(emptyTag),
          NavigationChild.lecture(lectures['lecAfter']!),
        ],
        'tagEmpty': const [],
      },
      metaChildren: const {},
      seriesLectures: const {},
    );
  }

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) async {
    return switch (target) {
      NavigationTagUserTarget(:final id) => _navChildren[id] ?? const [],
      MetaTagUserTarget(:final id) => _metaChildren[id] ?? const [],
      _ => throw ArgumentError('unsupported $target'),
    };
  }

  @override
  Future<Lecture> getLecture(String lectureId) async => _lectures[lectureId]!;

  @override
  Future<Series> getSeries(String seriesId) async => _series[seriesId]!;

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) async {
    final ids = _seriesLectures[seriesId] ?? const [];
    return ids.map((id) => _lectures[id]!).toList();
  }

  @override
  Future<HomeData> getHomeData() async => const HomeData();

  @override
  Future<List<NavigationCrumb>> resolveTags(List<UserTarget> targets) async =>
      const [];
}
