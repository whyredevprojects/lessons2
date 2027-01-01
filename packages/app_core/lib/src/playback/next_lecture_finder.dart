import 'package:data_models/data_models.dart';

import '../content/extra_content.dart';
import 'lecture_series.dart';
import 'next_lecture_resolver.dart';

/// Locates the next playable [Lecture] after a finished one by walking the
/// single-parent tree. Returns `(lecture, seriesId)` where `seriesId` is
/// non-null when the next lecture lives inside a series.
///
/// Extra items (reachable, but behind "More") are skipped: from a class that
/// is not effectively extra, at every level of the walk; from an extra class,
/// the walk goes on normally while it stays inside the class's extra root,
/// and skips extras again once it climbs out of it.
class NextLectureFinder implements NextLectureResolver {
  final ContentDataSource _source;

  NextLectureFinder(this._source);

  @override
  Future<(Lecture, String?)?> findNext(
    Lecture finished, {
    String? seriesId,
  }) async {
    // The series it is played in: the one given, else the one its parent is.
    seriesId ??= (await seriesOfLecture(_source, finished))?.id;
    final insideRoot = await _containersInsideExtraRoot(finished, seriesId);
    if (seriesId != null) {
      return _findNextInSeries(finished, seriesId, insideRoot);
    }
    return _findNextInNavTree(
      finished.id,
      finished.parentId,
      insideRoot: insideRoot,
      visited: <String>{},
    );
  }

  /// Keys of the containers (series, tags) between [finished] and its extra
  /// root, the root included: inside them extras are not skipped. Empty when
  /// [finished] is not effectively extra, or is its own extra root.
  Future<Set<String>> _containersInsideExtraRoot(
    Lecture finished,
    String? seriesId,
  ) async {
    final List<ExtraChainLink> chain;
    try {
      chain = await extraChainOfLecture(_source, finished, seriesId: seriesId);
    } catch (_) {
      // Ancestry unknown: treat the class as not extra.
      return const {};
    }
    final rootIndex = chain.indexWhere((l) => l.extra);
    if (rootIndex <= 0) return const {};
    return {for (final l in chain.sublist(1, rootIndex + 1)) l.target.key};
  }

  Future<(Lecture, String?)?> _findNextInSeries(
    Lecture finished,
    String seriesId,
    Set<String> insideRoot,
  ) async {
    final series = await _source.getSeries(seriesId);
    final idx = series.lectureRefs.indexOf(finished.id);
    if (idx < 0) return null;

    final skipExtras = !insideRoot.contains(UserTarget.series(seriesId).key);
    for (final id in series.lectureRefs.sublist(idx + 1)) {
      final next = await _source.getLecture(id);
      if (skipExtras && next.extra) continue;
      return (next, seriesId);
    }

    // Last in series — continue from the series' position in its parent tag.
    return _findNextInNavTree(
      seriesId,
      series.parentId,
      isSeriesCursor: true,
      insideRoot: insideRoot,
      visited: <String>{},
    );
  }

  Future<(Lecture, String?)?> _findNextInNavTree(
    String cursorId,
    String? parentId, {
    bool isSeriesCursor = false,
    required Set<String> insideRoot,
    required Set<String> visited,
  }) async {
    if (parentId == null) return null;
    if (!visited.add(parentId)) return null;

    final children = await _source.getChildren(
      UserTarget.navigationTag(parentId),
    );
    final idx = _indexOfCursor(children, cursorId, isSeriesCursor);
    if (idx < 0) return null;

    final skipExtras = !insideRoot.contains(
      UserTarget.navigationTag(parentId).key,
    );
    for (final sibling in children.sublist(idx + 1)) {
      if (skipExtras && sibling.extra) continue;
      final found = await _firstPlayableIn(sibling, skipExtras: skipExtras);
      if (found != null) return found;
    }

    // Nothing after cursor in this tag — walk up one level.
    final grandParentId = await _getTagParentId(parentId);
    return _findNextInNavTree(
      parentId,
      grandParentId,
      insideRoot: insideRoot,
      visited: visited,
    );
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
        if (child case LectureChild(:final lecture)
            when lecture.id == cursorId) {
          return i;
        }
        if (child case SubTagChild(:final tag) when tag.id == cursorId) {
          return i;
        }
      }
    }
    return -1;
  }

  /// The first playable lecture in [child] (not itself skipped). With
  /// [skipExtras], extras inside it are skipped too.
  Future<(Lecture, String?)?> _firstPlayableIn(
    NavigationChild child, {
    required bool skipExtras,
  }) async {
    return switch (child) {
      LectureChild(:final lecture) when lecture.playableMedia != null => (
        lecture,
        null,
      ),
      LectureChild() => null,
      SeriesChild(:final series) => _firstInSeries(series, skipExtras),
      SubTagChild(:final tag) => _firstInTag(tag.id, skipExtras),
      MetaTagChild() => null,
    };
  }

  Future<(Lecture, String?)?> _firstInSeries(
    Series series,
    bool skipExtras,
  ) async {
    for (final id in series.lectureRefs) {
      final lecture = await _source.getLecture(id);
      if (skipExtras && lecture.extra) continue;
      return lecture.playableMedia == null ? null : (lecture, series.id);
    }
    return null;
  }

  Future<(Lecture, String?)?> _firstInTag(String tagId, bool skipExtras) async {
    final children = await _source.getChildren(UserTarget.navigationTag(tagId));
    for (final child in children) {
      if (skipExtras && child.extra) continue;
      final found = await _firstPlayableIn(child, skipExtras: skipExtras);
      if (found != null) return found;
    }
    return null;
  }

  Future<String?> _getTagParentId(String tagId) async {
    final tag = await _source.getNavigationTag(tagId);
    return tag.parentId;
  }
}
