import 'package:data_models/data_models.dart';

import 'next_lecture_resolver.dart';

/// Locates the next playable [Lecture] after a finished one by walking the
/// single-parent tree. Returns `(lecture, seriesId)` where `seriesId` is
/// non-null when the next lecture lives inside a series.
class NextLectureFinder implements NextLectureResolver {
  final ContentDataSource _source;

  NextLectureFinder(this._source);

  Future<(Lecture, String?)?> findNext(
    Lecture finished, {
    String? seriesId,
  }) async {
    if (seriesId != null) {
      return _findNextInSeries(finished, seriesId);
    }
    return _findNextInNavTree(
      finished.id,
      finished.parentId,
      visited: <String>{},
    );
  }

  Future<(Lecture, String?)?> _findNextInSeries(
    Lecture finished,
    String seriesId,
  ) async {
    final series = await _source.getSeries(seriesId);
    final idx = series.lectureRefs.indexOf(finished.id);
    if (idx < 0) return null;

    if (idx + 1 < series.lectureRefs.length) {
      final next = await _source.getLecture(series.lectureRefs[idx + 1]);
      return (next, seriesId);
    }

    // Last in series — continue from the series' position in its parent tag.
    return _findNextInNavTree(
      seriesId,
      series.parentId,
      isSeriesCursor: true,
      visited: <String>{},
    );
  }

  Future<(Lecture, String?)?> _findNextInNavTree(
    String cursorId,
    String? parentId, {
    bool isSeriesCursor = false,
    required Set<String> visited,
  }) async {
    if (parentId == null) return null;
    if (!visited.add(parentId)) return null;

    final children = await _source.getChildren(
      UserTarget.navigationTag(parentId),
    );
    final idx = _indexOfCursor(children, cursorId, isSeriesCursor);
    if (idx < 0) return null;

    for (final sibling in children.sublist(idx + 1)) {
      final found = await _firstPlayableIn(sibling);
      if (found != null) return found;
    }

    // Nothing after cursor in this tag — walk up one level.
    final grandParentId = await _getTagParentId(parentId);
    return _findNextInNavTree(parentId, grandParentId, visited: visited);
  }

  int _indexOfCursor(
    List<NavigationChild> children,
    String cursorId,
    bool isSeriesCursor,
  ) {
    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      if (isSeriesCursor) {
        if (child case SeriesChild(:final series) when series.id == cursorId) {
          return i;
        }
      } else {
        // Cursor can be a lecture (first call) or a sub-tag (recursive popup).
        if (child case LectureChild(
          :final lecture,
        ) when lecture.id == cursorId) {
          return i;
        }
        if (child case SubTagChild(:final tag) when tag.id == cursorId) {
          return i;
        }
      }
    }
    return -1;
  }

  Future<(Lecture, String?)?> _firstPlayableIn(NavigationChild child) async {
    return switch (child) {
      LectureChild(:final lecture) when lecture.representations.isNotEmpty => (
        lecture,
        null,
      ),
      LectureChild() => null,
      SeriesChild(:final series) => _firstInSeries(series),
      SubTagChild(:final tag) => _firstInTag(tag.id),
      MetaTagChild() => null,
    };
  }

  Future<(Lecture, String?)?> _firstInSeries(Series series) async {
    if (series.lectureRefs.isEmpty) return null;
    final lecture = await _source.getLecture(series.lectureRefs.first);
    return lecture.representations.isEmpty ? null : (lecture, series.id);
  }

  Future<(Lecture, String?)?> _firstInTag(String tagId) async {
    final children = await _source.getChildren(UserTarget.navigationTag(tagId));
    for (final child in children) {
      final found = await _firstPlayableIn(child);
      if (found != null) return found;
    }
    return null;
  }

  Future<String?> _getTagParentId(String tagId) async {
    final tag = await _source.getNavigationTag(tagId);
    return tag.parentId;
  }
}
