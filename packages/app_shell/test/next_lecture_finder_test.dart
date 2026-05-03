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
        seriesId: 'seriesS1',
      );

      expect(next?.$1.id, 'lecS1b');
    });

    test('in-series, last → next sibling is sub-tag, descend', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecS1b'),
        seriesId: 'seriesS1',
      );

      expect(next?.$1.id, 'lecAsub1');
    });

    test('in-series, last → next sibling is bare lecture', () async {
      final source = _Fixture.bareLectureAfterSeries();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecS1b'),
        seriesId: 'seriesS1',
      );

      expect(next?.$1.id, 'lecAfterSeries');
    });

    test('in-series, last → next sibling is another series', () async {
      final source = _Fixture.seriesAfterSeries();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecS1b'),
        seriesId: 'seriesS1',
      );

      expect(next?.$1.id, 'lecS2a');
    });

    test('direct lecture under nav tag, descends into next series', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(source.lecture('lecA1'));

      expect(next?.$1.id, 'lecS1a');
    });

    test('end of branch, pop to outer parent and continue', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(source.lecture('lecAsub1'));

      expect(next?.$1.id, 'lecS2a');
    });

    test('after second pop, reaches lecRoot1', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        source.lecture('lecS2a'),
        seriesId: 'seriesS2',
      );

      expect(next?.$1.id, 'lecRoot1');
    });

    test('end of everything returns null', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(source.lecture('lecRoot1'));

      expect(next, isNull);
    });

    test('no parentId returns null', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        const Lecture(id: 'orphan', title: 'X', durationSeconds: 0),
      );

      expect(next, isNull);
    });

    test('lecture not in parent list returns null gracefully', () async {
      final source = _Fixture.standard();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(
        const Lecture(
          id: 'unknown',
          title: 'X',
          durationSeconds: 0,
          parentId: 'tagA',
        ),
      );

      expect(next, isNull);
    });

    test('empty series in path is skipped', () async {
      final source = _Fixture.emptySeriesInPath();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(source.lecture('lecBefore'));

      expect(next?.$1.id, 'lecAfter');
    });

    test(
      'returns next lecture even when its representations are empty',
      () async {
        // NextLectureFinder does not filter by playability within a series.
        // PlaybackNotifier._maybeAutoplayNext aborts autoplay when the
        // returned lecture has no representations rather than skipping ahead.
        final source = _Fixture.standard();
        final finder = NextLectureFinder(source);

        final next = await finder.findNext(
          source.lecture('lecS1a'),
          seriesId: 'seriesS1',
        );

        expect(next?.$1.id, 'lecS1b');
        expect(next!.$1.representations, isEmpty);
      },
    );

    test('empty sub-tag in path is skipped', () async {
      final source = _Fixture.emptySubTagInPath();
      final finder = NextLectureFinder(source);

      final next = await finder.findNext(source.lecture('lecBefore'));

      expect(next?.$1.id, 'lecAfter');
    });

    test('parent-chain cycle terminates with null', () async {
      final source = _Fixture.cyclicParentChain();
      final finder = NextLectureFinder(source);

      final result = await finder
          .findNext(source.lecture('lecCyc'))
          .timeout(const Duration(seconds: 2));

      expect(result, isNull);
    });
  });
}

class _Fixture implements ContentDataSource {
  final Map<String, Lecture> _lectures;
  final Map<String, Series> _series;
  final Map<String, List<NavigationChild>> _navChildren;
  final Map<String, NavigationTag> _navigationTags;

  _Fixture._({
    required Map<String, Lecture> lectures,
    required Map<String, Series> series,
    required Map<String, List<NavigationChild>> navChildren,
  }) : _lectures = lectures,
       _series = series,
       _navChildren = navChildren,
       _navigationTags = _buildTagMap(navChildren);

  static Map<String, NavigationTag> _buildTagMap(
    Map<String, List<NavigationChild>> navChildren,
  ) {
    final result = <String, NavigationTag>{};
    for (final children in navChildren.values) {
      for (final child in children) {
        if (child case SubTagChild(:final tag)) {
          result[tag.id] = tag;
        }
      }
    }
    // Synthesize root-level tags (keys that own children but were never
    // listed as someone's sub-tag) with no parent.
    for (final id in navChildren.keys) {
      result.putIfAbsent(id, () => NavigationTag(id: id, title: id));
    }
    return result;
  }

  Lecture lecture(String id) => _lectures[id]!;

  factory _Fixture.standard() {
    const rep = MediaRepresentation(
      id: 'r',
      url: 'https://example.com/audio.mp3',
      type: 'audio',
    );
    Lecture lec(String id, {String? parentId}) => Lecture(
      id: id,
      title: id,
      durationSeconds: 1000,
      parentId: parentId,
      representations: const [rep],
    );
    Lecture lecNoRep(String id) =>
        Lecture(id: id, title: id, durationSeconds: 1000);

    const tagA = NavigationTag(id: 'tagA', title: 'A', parentId: 'root');
    const tagAsub = NavigationTag(
      id: 'tagAsub',
      title: 'Asub',
      parentId: 'tagA',
    );
    const tagB = NavigationTag(id: 'tagB', title: 'B', parentId: 'root');

    final lectures = <String, Lecture>{
      'lecA1': lec('lecA1', parentId: 'tagA'),
      'lecS1a': lec('lecS1a'),
      'lecS1b': lecNoRep('lecS1b'),
      'lecAsub1': lec('lecAsub1', parentId: 'tagAsub'),
      'lecS2a': lec('lecS2a'),
      'lecRoot1': lec('lecRoot1', parentId: 'root'),
    };

    final series = <String, Series>{
      'seriesS1': const Series(
        id: 'seriesS1',
        title: 'S1',
        lectureRefs: ['lecS1a', 'lecS1b'],
        parentId: 'tagA',
      ),
      'seriesS2': const Series(
        id: 'seriesS2',
        title: 'S2',
        lectureRefs: ['lecS2a'],
        parentId: 'tagB',
      ),
    };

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
      'tagAsub': [NavigationChild.lecture(lectures['lecAsub1']!)],
      'tagB': [NavigationChild.series(series['seriesS2']!)],
    };

    return _Fixture._(
      lectures: lectures,
      series: series,
      navChildren: navChildren,
    );
  }

  factory _Fixture.bareLectureAfterSeries() {
    const rep = MediaRepresentation(
      id: 'r',
      url: 'https://example.com/audio.mp3',
      type: 'audio',
    );
    Lecture lec(String id) => Lecture(
      id: id,
      title: id,
      durationSeconds: 1000,
      representations: const [rep],
    );
    Lecture lecNoRep(String id) =>
        Lecture(id: id, title: id, durationSeconds: 1000);

    final lectures = <String, Lecture>{
      'lecS1a': lec('lecS1a'),
      'lecS1b': lecNoRep('lecS1b'),
      'lecAfterSeries': lec('lecAfterSeries'),
    };

    final series = <String, Series>{
      'seriesS1': const Series(
        id: 'seriesS1',
        title: 'S1',
        lectureRefs: ['lecS1a', 'lecS1b'],
        parentId: 'tagA',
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
    );
  }

  factory _Fixture.seriesAfterSeries() {
    const rep = MediaRepresentation(
      id: 'r',
      url: 'https://example.com/audio.mp3',
      type: 'audio',
    );
    Lecture lec(String id) => Lecture(
      id: id,
      title: id,
      durationSeconds: 1000,
      representations: const [rep],
    );
    Lecture lecNoRep(String id) =>
        Lecture(id: id, title: id, durationSeconds: 1000);

    final lectures = <String, Lecture>{
      'lecS1a': lec('lecS1a'),
      'lecS1b': lecNoRep('lecS1b'),
      'lecS2a': lec('lecS2a'),
    };

    final series = <String, Series>{
      'seriesS1': const Series(
        id: 'seriesS1',
        title: 'S1',
        lectureRefs: ['lecS1a', 'lecS1b'],
        parentId: 'tagA',
      ),
      'seriesS2': const Series(
        id: 'seriesS2',
        title: 'S2',
        lectureRefs: ['lecS2a'],
        parentId: 'tagA',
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
    );
  }

  factory _Fixture.emptySeriesInPath() {
    const rep = MediaRepresentation(
      id: 'r',
      url: 'https://example.com/audio.mp3',
      type: 'audio',
    );
    Lecture lec(String id, {String? parentId}) => Lecture(
      id: id,
      title: id,
      durationSeconds: 1000,
      parentId: parentId,
      representations: const [rep],
    );

    final lectures = <String, Lecture>{
      'lecBefore': lec('lecBefore', parentId: 'tagA'),
      'lecAfter': lec('lecAfter'),
    };
    const emptySeries = Series(id: 'sEmpty', title: 'Empty');

    return _Fixture._(
      lectures: lectures,
      series: const {'sEmpty': emptySeries},
      navChildren: {
        'tagA': [
          NavigationChild.lecture(lectures['lecBefore']!),
          const NavigationChild.series(emptySeries),
          NavigationChild.lecture(lectures['lecAfter']!),
        ],
      },
    );
  }

  factory _Fixture.emptySubTagInPath() {
    const rep = MediaRepresentation(
      id: 'r',
      url: 'https://example.com/audio.mp3',
      type: 'audio',
    );
    Lecture lec(String id, {String? parentId}) => Lecture(
      id: id,
      title: id,
      durationSeconds: 1000,
      parentId: parentId,
      representations: const [rep],
    );

    final lectures = <String, Lecture>{
      'lecBefore': lec('lecBefore', parentId: 'tagA'),
      'lecAfter': lec('lecAfter'),
    };
    const emptyTag = NavigationTag(id: 'tagEmpty', title: 'Empty');

    return _Fixture._(
      lectures: lectures,
      series: const {},
      navChildren: {
        'tagA': [
          NavigationChild.lecture(lectures['lecBefore']!),
          const NavigationChild.subTag(emptyTag),
          NavigationChild.lecture(lectures['lecAfter']!),
        ],
        'tagEmpty': const [],
      },
    );
  }

  factory _Fixture.cyclicParentChain() {
    const rep = MediaRepresentation(
      id: 'r',
      url: 'https://example.com/audio.mp3',
      type: 'audio',
    );
    final lectures = <String, Lecture>{
      'lecCyc': Lecture(
        id: 'lecCyc',
        title: 'lecCyc',
        durationSeconds: 1000,
        parentId: 'tagA',
        representations: const [rep],
      ),
    };
    // Self-loop: tagA's parent is tagA itself — minimal cycle that exercises
    // the visited-set guard in _findNextInNavTree.
    const tagA = NavigationTag(id: 'tagA', title: 'A', parentId: 'tagA');

    return _Fixture._(
      lectures: lectures,
      series: const {},
      navChildren: {
        'tagA': [
          const NavigationChild.subTag(tagA),
          NavigationChild.lecture(lectures['lecCyc']!),
        ],
      },
    );
  }

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) async {
    return switch (target) {
      NavigationTagUserTarget(:final id) => _navChildren[id] ?? const [],
      _ => const [],
    };
  }

  @override
  Future<Lecture> getLecture(String lectureId) async => _lectures[lectureId]!;

  @override
  Future<Series> getSeries(String seriesId) async => _series[seriesId]!;

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) async {
    final s = _series[seriesId];
    if (s == null) return const [];
    return [for (final id in s.lectureRefs) _lectures[id]!];
  }

  @override
  Future<HomeData> getHomeData() async => const HomeData();

  @override
  Future<List<NavigationCrumb>> resolveTags(List<UserTarget> targets) async {
    return targets.expand((target) {
      if (target case NavigationTagUserTarget(:final id)) {
        final tag = _navigationTags[id];
        if (tag == null || tag.parentId == null) return const <NavigationCrumb>[];
        return [NavigationCrumb(title: tag.title, target: NavigationChild.subTag(tag))];
      }
      return const <NavigationCrumb>[];
    }).toList();
  }

  @override
  Future<NavigationTag> getNavigationTag(String id) async =>
      _navigationTags[id] ??
      (throw ArgumentError('Unknown nav tag in fixture: $id'));

  @override
  Future<MetaTag> getMetaTag(String id) async =>
      throw UnimplementedError('Fixture does not provide meta tags');
}
