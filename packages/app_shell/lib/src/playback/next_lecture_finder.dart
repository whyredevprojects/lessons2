import 'package:data_models/data_models.dart';

/// Locates the next playable [Lecture] following a finished one, using the
/// breadcrumb trail the user took to reach it as the traversal scaffold.
///
/// The algorithm walks each breadcrumb parent from inner to outer; for each,
/// it scans later siblings of the current cursor and descends into the first
/// one that contains a playable lecture. When no later sibling exists, it
/// pops up to the next breadcrumb and resumes the walk relative to that
/// parent's children.
class NextLectureFinder {
  final ContentDataSource _source;

  NextLectureFinder(this._source);

  /// Returns the lecture that should play after [finished], or `null` if
  /// none can be found within the breadcrumb chain.
  Future<Lecture?> findNext(
    Lecture finished,
    List<UserTarget> breadcrumbs,
  ) async {
    if (breadcrumbs.isEmpty) return null;

    String cursorId = finished.id;
    _CursorKind cursorKind = _CursorKind.lecture;
    final visitedTagIds = <String>{};

    for (final parent in breadcrumbs.reversed) {
      final siblings = await _childrenOf(parent);
      final idx = _indexOf(siblings, cursorId, cursorKind);
      if (idx < 0) return null;

      for (final sib in siblings.sublist(idx + 1)) {
        final found = await _firstPlayableLectureIn(sib, visitedTagIds);
        if (found != null) return found;
      }

      cursorId = _idOf(parent);
      cursorKind = _kindOf(parent);
    }

    return null;
  }

  Future<List<_Sibling>> _childrenOf(UserTarget parent) async {
    switch (parent) {
      case SeriesUserTarget(:final id):
        final lectures = await _source.getSeriesLectures(id);
        return lectures.map((l) => _Sibling.lecture(l)).toList();
      case NavigationTagUserTarget():
      case MetaTagUserTarget():
        final children = await _source.getChildren(parent);
        return children.map(_navChildToSibling).toList();
      case LectureUserTarget():
        return const [];
    }
  }

  int _indexOf(List<_Sibling> siblings, String id, _CursorKind kind) {
    for (var i = 0; i < siblings.length; i++) {
      final s = siblings[i];
      switch (s) {
        case _LectureSibling(:final lecture):
          if (kind == _CursorKind.lecture && lecture.id == id) return i;
        case _SeriesSibling(:final series):
          if (kind == _CursorKind.series && series.id == id) return i;
        case _NavTagSibling(:final tag):
          if (kind == _CursorKind.navTag && tag.id == id) return i;
        case _MetaTagSibling(:final tag):
          if (kind == _CursorKind.metaTag && tag.id == id) return i;
      }
    }
    return -1;
  }

  Future<Lecture?> _firstPlayableLectureIn(
    _Sibling sibling,
    Set<String> visitedTagIds,
  ) async {
    switch (sibling) {
      case _LectureSibling(:final lecture):
        return lecture;
      case _SeriesSibling(:final series):
        final lectures = await _source.getSeriesLectures(series.id);
        return lectures.isEmpty ? null : lectures.first;
      case _NavTagSibling(:final tag):
        if (!visitedTagIds.add('nav:${tag.id}')) return null;
        final children = await _source.getChildren(
          UserTarget.navigationTag(tag.id),
        );
        for (final c in children) {
          final found = await _firstPlayableLectureIn(
            _navChildToSibling(c),
            visitedTagIds,
          );
          if (found != null) return found;
        }
        return null;
      case _MetaTagSibling(:final tag):
        if (!visitedTagIds.add('meta:${tag.id}')) return null;
        final children = await _source.getChildren(
          UserTarget.metaTag(tag.id),
        );
        for (final c in children) {
          final found = await _firstPlayableLectureIn(
            _navChildToSibling(c),
            visitedTagIds,
          );
          if (found != null) return found;
        }
        return null;
    }
  }

  static _Sibling _navChildToSibling(NavigationChild child) {
    return switch (child) {
      LectureChild(:final lecture) => _Sibling.lecture(lecture),
      SeriesChild(:final series) => _Sibling.series(series),
      SubTagChild(:final tag) => _Sibling.navTag(tag),
      MetaTagChild(:final tag) => _Sibling.metaTag(tag),
    };
  }

  static String _idOf(UserTarget target) => switch (target) {
        LectureUserTarget(:final id) => id,
        SeriesUserTarget(:final id) => id,
        NavigationTagUserTarget(:final id) => id,
        MetaTagUserTarget(:final id) => id,
      };

  static _CursorKind _kindOf(UserTarget target) => switch (target) {
        LectureUserTarget() => _CursorKind.lecture,
        SeriesUserTarget() => _CursorKind.series,
        NavigationTagUserTarget() => _CursorKind.navTag,
        MetaTagUserTarget() => _CursorKind.metaTag,
      };
}

enum _CursorKind { lecture, series, navTag, metaTag }

sealed class _Sibling {
  const _Sibling();
  factory _Sibling.lecture(Lecture lecture) = _LectureSibling;
  factory _Sibling.series(Series series) = _SeriesSibling;
  factory _Sibling.navTag(NavigationTag tag) = _NavTagSibling;
  factory _Sibling.metaTag(MetaTag tag) = _MetaTagSibling;
}

final class _LectureSibling extends _Sibling {
  final Lecture lecture;
  const _LectureSibling(this.lecture);
}

final class _SeriesSibling extends _Sibling {
  final Series series;
  const _SeriesSibling(this.series);
}

final class _NavTagSibling extends _Sibling {
  final NavigationTag tag;
  const _NavTagSibling(this.tag);
}

final class _MetaTagSibling extends _Sibling {
  final MetaTag tag;
  const _MetaTagSibling(this.tag);
}
