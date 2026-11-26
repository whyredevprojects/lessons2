import 'package:data_models/data_models.dart';

/// A small catalog with extra items at every level, built from `parentId`
/// and `displayOrder` like the real data sources:
///
/// ```
/// R (top level)
/// ├── A
/// │   ├── a1
/// │   ├── X  (extra tag)
/// │   │   ├── x1, x2
/// │   │   └── XS (series: xs1)
/// │   ├── S  (series: s1, s2 (extra), s3)
/// │   ├── a2
/// │   ├── Y  (extra series: y1)
/// │   └── a3
/// └── B
///     └── b1
/// E (top level, extra tag)
/// └── e1
/// ```
class ExtraTreeFixture implements ContentDataSource {
  ExtraTreeFixture() {
    void tag(String id, {String? parent, int order = 0, bool extra = false}) =>
        tags[id] = NavigationTag(
          id: id,
          title: id,
          parentId: parent,
          displayOrder: order,
          extra: extra,
        );
    void lec(String id, String parent, int order, {bool extra = false}) =>
        lectures[id] = Lecture(
          id: id,
          title: id,
          durationSeconds: 100,
          parentId: parent,
          displayOrder: order,
          extra: extra,
          representations: [
            MediaRepresentation(
              id: '${id}_r',
              url: 'https://x/$id.mp3',
              type: 'audio',
            ),
          ],
        );
    void ser(
      String id,
      String parent,
      int order,
      List<String> refs, {
      bool extra = false,
    }) => series[id] = Series(
      id: id,
      title: id,
      parentId: parent,
      displayOrder: order,
      lectureRefs: refs,
      extra: extra,
    );

    tag('R');
    tag('A', parent: 'R', order: 0);
    tag('B', parent: 'R', order: 1);
    tag('E', extra: true);
    lec('a1', 'A', 0);
    tag('X', parent: 'A', order: 1, extra: true);
    lec('x1', 'X', 0);
    lec('x2', 'X', 1);
    ser('XS', 'X', 2, ['xs1']);
    lec('xs1', 'XS', 0);
    ser('S', 'A', 2, ['s1', 's2', 's3']);
    lec('s1', 'S', 0);
    lec('s2', 'S', 1, extra: true);
    lec('s3', 'S', 2);
    lec('a2', 'A', 3);
    ser('Y', 'A', 4, ['y1'], extra: true);
    lec('y1', 'Y', 0);
    lec('a3', 'A', 5);
    lec('b1', 'B', 0);
    lec('e1', 'E', 0);
  }

  final tags = <String, NavigationTag>{};
  final lectures = <String, Lecture>{};
  final series = <String, Series>{};

  /// Top-level items; the home tile of `E` is extra, like its tag.
  List<TopLevelItem> topLevelItems = const [
    TopLevelItem(
      id: 'R',
      title: 'R',
      target: TopLevelTarget.navigationTag('R'),
    ),
    TopLevelItem(
      id: 'E',
      title: 'E',
      target: TopLevelTarget.navigationTag('E'),
      extra: true,
    ),
  ];

  Lecture lecture(String id) => lectures[id]!;

  @override
  Future<HomeData> getHomeData() async =>
      HomeData(topLevelItems: topLevelItems);

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) async {
    if (target is! NavigationTagUserTarget) return const [];
    final id = target.id;
    final children = <(int, NavigationChild)>[
      for (final t in tags.values)
        if (t.parentId == id) (t.displayOrder, NavigationChild.subTag(t)),
      for (final l in lectures.values)
        if (l.parentId == id) (l.displayOrder, NavigationChild.lecture(l)),
      for (final s in series.values)
        if (s.parentId == id) (s.displayOrder, NavigationChild.series(s)),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final (_, c) in children) c];
  }

  @override
  Future<Lecture> getLecture(String lectureId) async =>
      lectures[lectureId] ??
      (throw ContentNotFoundException(kind: 'lecture', id: lectureId));

  @override
  Future<Series> getSeries(String seriesId) async =>
      series[seriesId] ??
      (throw ContentNotFoundException(kind: 'series', id: seriesId));

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) async => [
    for (final id in (await getSeries(seriesId)).lectureRefs) lectures[id]!,
  ];

  @override
  Future<NavigationTag> getNavigationTag(String id) async =>
      tags[id] ??
      (throw ContentNotFoundException(kind: 'navigationTag', id: id));

  @override
  Future<MetaTag> getMetaTag(String id) async =>
      throw ContentNotFoundException(kind: 'metaTag', id: id);

  @override
  Future<List<NavigationCrumb>> resolveTags(List<UserTarget> targets) async =>
      const [];
}
