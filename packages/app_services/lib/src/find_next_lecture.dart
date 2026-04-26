import 'package:data_models/data_models.dart';

/// Returns the lecture that should auto-play after [current] finishes, given
/// the breadcrumb trail the user followed to reach it. Returns `null` if no
/// suitable next lecture is found.
///
/// Walks at most two levels up the breadcrumb chain:
///
/// 1. The immediate parent (`breadcrumbs.last`) — typically the containing
///    series. The next-sibling lecture is returned if one exists.
/// 2. If the parent has no next lecture, the grandparent
///    (`breadcrumbs[len - 2]`) is consulted. The sibling immediately after
///    the parent is inspected: if it's a series, its first lecture is
///    returned; if it's a lecture, that lecture is returned; otherwise the
///    search stops.
///
/// We deliberately do not recurse further up the chain.
Future<Lecture?> findNextLecture(
  ContentDataSource source,
  Lecture current,
  List<UserTarget> breadcrumbs,
) async {
  if (breadcrumbs.isEmpty) return null;

  final level1 = await _nextPlayableAfter(
    source: source,
    parent: breadcrumbs.last,
    childTarget: UserTarget.lecture(current.id),
  );
  if (level1 != null) return level1;

  if (breadcrumbs.length < 2) return null;
  return _nextPlayableAfter(
    source: source,
    parent: breadcrumbs[breadcrumbs.length - 2],
    childTarget: breadcrumbs.last,
  );
}

Future<Lecture?> _nextPlayableAfter({
  required ContentDataSource source,
  required UserTarget parent,
  required UserTarget childTarget,
}) async {
  final children = await source.getChildren(parent);
  final wantedKey = childTarget.key;
  final index = children.indexWhere((c) => _childKey(c) == wantedKey);
  if (index < 0 || index + 1 >= children.length) return null;

  final next = children[index + 1];
  switch (next) {
    case LectureChild(:final lecture):
      return lecture;
    case SeriesChild(:final series):
      final lectures = await source.getSeriesLectures(series.id);
      return lectures.isEmpty ? null : lectures.first;
    case SubTagChild():
    case MetaTagChild():
      return null;
  }
}

String _childKey(NavigationChild child) => switch (child) {
  LectureChild(:final lecture) => 'lecture:${lecture.id}',
  SeriesChild(:final series) => 'series:${series.id}',
  SubTagChild(:final tag) => 'nav:${tag.id}',
  MetaTagChild(:final tag) => 'meta:${tag.id}',
};
