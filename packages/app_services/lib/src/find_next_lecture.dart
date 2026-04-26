import 'package:data_models/data_models.dart';

/// Returns the lecture that should auto-play after [current] finishes and the
/// breadcrumb trail leading to it, given the trail the user followed to reach
/// [current]. Returns `null` if no suitable next lecture is found.
///
/// Walks at most two levels up the breadcrumb chain:
///
/// 1. The immediate parent (`breadcrumbs.last`) — typically the containing
///    series. The next-sibling lecture is returned if one exists, with the
///    same breadcrumbs.
/// 2. If the parent has no next lecture, the grandparent
///    (`breadcrumbs[len - 2]`) is consulted. The sibling immediately after
///    the parent is inspected: if it's a series, its first lecture is
///    returned with updated breadcrumbs pointing at that series; if it's a
///    lecture, that lecture is returned with the grandparent as the sole
///    breadcrumb; otherwise the search stops.
///
/// We deliberately do not recurse further up the chain.
Future<({Lecture lecture, List<UserTarget> breadcrumbs})?>  findNextLecture(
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
  if (level1 != null) return (lecture: level1, breadcrumbs: breadcrumbs);

  if (breadcrumbs.length < 2) return null;

  final grandparent = breadcrumbs[breadcrumbs.length - 2];
  final parentKey = breadcrumbs.last.key;
  final siblings = await source.getChildren(grandparent);
  final parentIndex = siblings.indexWhere((c) => _childKey(c) == parentKey);
  if (parentIndex < 0 || parentIndex + 1 >= siblings.length) return null;

  final prefix = breadcrumbs.sublist(0, breadcrumbs.length - 1);
  switch (siblings[parentIndex + 1]) {
    case LectureChild(:final lecture):
      return (lecture: lecture, breadcrumbs: prefix);
    case SeriesChild(:final series):
      final lectures = await source.getSeriesLectures(series.id);
      if (lectures.isEmpty) return null;
      return (
        lecture: lectures.first,
        breadcrumbs: [...prefix, UserTarget.series(series.id)],
      );
    case SubTagChild():
    case MetaTagChild():
      return null;
  }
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
