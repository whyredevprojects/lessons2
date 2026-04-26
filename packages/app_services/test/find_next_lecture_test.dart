import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('findNextLecture', () {
    Lecture lec(String id) =>
        Lecture(id: id, title: 'Lecture $id', durationSeconds: 0);
    Series ser(String id) => Series(id: id, title: 'Series $id');
    NavigationTag tag(String id) => NavigationTag(id: id, title: 'Tag $id');
    MetaTag meta(String id) => MetaTag(id: id, title: 'Meta $id', category: 'x');

    test('returns null when breadcrumbs are empty', () async {
      final source = _FakeSource();
      final result = await findNextLecture(source, lec('a'), const []);
      expect(result, isNull);
    });

    test('returns next lecture in series for middle position', () async {
      final source = _FakeSource(
        children: {
          'series:s1': [
            NavigationChild.lecture(lec('a')),
            NavigationChild.lecture(lec('b')),
            NavigationChild.lecture(lec('c')),
          ],
        },
      );
      final result = await findNextLecture(
        source,
        lec('a'),
        const [
          NavigationTagUserTarget('torah'),
          SeriesUserTarget('s1'),
        ],
      );
      expect(result?.lecture.id, 'b');
      expect(result?.breadcrumbs, const [
        NavigationTagUserTarget('torah'),
        SeriesUserTarget('s1'),
      ]);
    });

    test('walks up to grandparent when at end of series', () async {
      final source = _FakeSource(
        children: {
          'series:s1': [
            NavigationChild.lecture(lec('a')),
            NavigationChild.lecture(lec('b')),
          ],
          'nav:torah': [
            NavigationChild.series(ser('s1')),
            NavigationChild.series(ser('s2')),
          ],
        },
        seriesLectures: {
          's2': [lec('c'), lec('d')],
        },
      );
      final result = await findNextLecture(
        source,
        lec('b'),
        const [
          NavigationTagUserTarget('torah'),
          SeriesUserTarget('s1'),
        ],
      );
      expect(result?.lecture.id, 'c');
      // Breadcrumbs must point at the new series, not the finished one.
      expect(result?.breadcrumbs, const [
        NavigationTagUserTarget('torah'),
        SeriesUserTarget('s2'),
      ]);
    });

    test('returns null when no next sibling at parent or grandparent',
        () async {
      final source = _FakeSource(
        children: {
          'series:s1': [
            NavigationChild.lecture(lec('a')),
            NavigationChild.lecture(lec('b')),
          ],
          'nav:torah': [NavigationChild.series(ser('s1'))],
        },
      );
      final result = await findNextLecture(
        source,
        lec('b'),
        const [
          NavigationTagUserTarget('torah'),
          SeriesUserTarget('s1'),
        ],
      );
      expect(result, isNull);
    });

    test(
      'stops at a sub-tag sibling (does not recurse into tag children)',
      () async {
        final source = _FakeSource(
          children: {
            'series:s1': [NavigationChild.lecture(lec('a'))],
            'nav:torah': [
              NavigationChild.series(ser('s1')),
              NavigationChild.subTag(tag('genesis')),
            ],
          },
        );
        final result = await findNextLecture(
          source,
          lec('a'),
          const [
            NavigationTagUserTarget('torah'),
            SeriesUserTarget('s1'),
          ],
        );
        expect(result, isNull);
      },
    );

    test('stops at a meta-tag sibling', () async {
      final source = _FakeSource(
        children: {
          'series:s1': [NavigationChild.lecture(lec('a'))],
          'nav:torah': [
            NavigationChild.series(ser('s1')),
            NavigationChild.metaTag(meta('speaker_cohen')),
          ],
        },
      );
      final result = await findNextLecture(
        source,
        lec('a'),
        const [
          NavigationTagUserTarget('torah'),
          SeriesUserTarget('s1'),
        ],
      );
      expect(result, isNull);
    });

    test('returns null when next grandparent series is empty', () async {
      final source = _FakeSource(
        children: {
          'series:s1': [NavigationChild.lecture(lec('a'))],
          'nav:torah': [
            NavigationChild.series(ser('s1')),
            NavigationChild.series(ser('s2')),
          ],
        },
        seriesLectures: {'s2': const []},
      );
      final result = await findNextLecture(
        source,
        lec('a'),
        const [
          NavigationTagUserTarget('torah'),
          SeriesUserTarget('s1'),
        ],
      );
      expect(result, isNull);
    });

    test(
      'returns next lecture when lecture sits directly under a tag',
      () async {
        final source = _FakeSource(
          children: {
            'nav:torah': [
              NavigationChild.lecture(lec('a')),
              NavigationChild.lecture(lec('b')),
            ],
          },
        );
        final result = await findNextLecture(
          source,
          lec('a'),
          const [NavigationTagUserTarget('torah')],
        );
        expect(result?.lecture.id, 'b');
        expect(result?.breadcrumbs, const [NavigationTagUserTarget('torah')]);
      },
    );

    test(
      'returns null at end of single-breadcrumb tag (no second level)',
      () async {
        final source = _FakeSource(
          children: {
            'nav:torah': [
              NavigationChild.lecture(lec('a')),
              NavigationChild.lecture(lec('b')),
            ],
          },
        );
        final result = await findNextLecture(
          source,
          lec('b'),
          const [NavigationTagUserTarget('torah')],
        );
        expect(result, isNull);
      },
    );

    test(
      'returns null when current lecture is missing from parent and no '
      'grandparent context exists',
      () async {
        final source = _FakeSource(
          children: {
            'series:s1': [NavigationChild.lecture(lec('a'))],
          },
        );
        final result = await findNextLecture(
          source,
          lec('missing'),
          const [SeriesUserTarget('s1')],
        );
        expect(result, isNull);
      },
    );

    test('grandparent next sibling that is a lecture is returned', () async {
      final source = _FakeSource(
        children: {
          'series:s1': [NavigationChild.lecture(lec('a'))],
          'nav:torah': [
            NavigationChild.series(ser('s1')),
            NavigationChild.lecture(lec('orphan')),
          ],
        },
      );
      final result = await findNextLecture(
        source,
        lec('a'),
        const [
          NavigationTagUserTarget('torah'),
          SeriesUserTarget('s1'),
        ],
      );
      expect(result?.lecture.id, 'orphan');
      // Lecture is directly under the tag — breadcrumbs drop the finished series.
      expect(result?.breadcrumbs, const [NavigationTagUserTarget('torah')]);
    });
  });
}

class _FakeSource implements ContentDataSource {
  _FakeSource({
    Map<String, List<NavigationChild>>? children,
    Map<String, List<Lecture>>? seriesLectures,
  })  : _children = children ?? const {},
        _seriesLectures = seriesLectures ?? const {};

  final Map<String, List<NavigationChild>> _children;
  final Map<String, List<Lecture>> _seriesLectures;

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) async =>
      _children[target.key] ?? const [];

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) async =>
      _seriesLectures[seriesId] ?? const [];

  @override
  Future<HomeData> getHomeData() async => const HomeData();

  @override
  Future<Lecture> getLecture(String lectureId) async =>
      throw UnimplementedError();

  @override
  Future<Series> getSeries(String seriesId) async => throw UnimplementedError();

  @override
  Future<List<NavigationCrumb>> resolveTags(List<UserTarget> targets) async =>
      throw UnimplementedError();
}
