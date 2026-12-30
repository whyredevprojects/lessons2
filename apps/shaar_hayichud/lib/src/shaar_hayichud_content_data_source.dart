import 'package:data_models/data_models.dart';

import 'shaar_hayichud_content.dart';

class ShaarHayichudContentDataSource implements ContentDataSource {
  ShaarHayichudContentDataSource(this._parsed)
    : _childIndex = _buildChildIndex(_parsed);

  final ShaarHayichudContent _parsed;
  final Map<String, List<NavigationChild>> _childIndex;

  static Map<String, List<NavigationChild>> _buildChildIndex(
    ShaarHayichudContent parsed,
  ) {
    final index = <String, List<NavigationChild>>{};

    for (final tag in parsed.navTags.values) {
      if (tag.parentId != null) {
        (index[tag.parentId!] ??= []).add(NavigationChild.subTag(tag));
      }
    }
    for (final lec in parsed.lectures.values) {
      if (lec.parentId != null) {
        (index[lec.parentId!] ??= []).add(NavigationChild.lecture(lec));
      }
    }
    for (final s in parsed.series.values) {
      if (s.parentId != null) {
        (index[s.parentId!] ??= []).add(NavigationChild.series(s));
      }
    }

    for (final children in index.values) {
      children.sort((a, b) => _orderOf(a).compareTo(_orderOf(b)));
    }
    return index;
  }

  static int _orderOf(NavigationChild child) => switch (child) {
    SubTagChild(:final tag) => tag.displayOrder,
    LectureChild(:final lecture) => lecture.displayOrder,
    SeriesChild(:final series) => series.displayOrder,
    MetaTagChild() => 0,
  };

  /// The nav tag [id], or a series of that id as one.
  ///
  /// A chapter that was a part of its own and is a series inside a part now
  /// (Rabbi Walters' 2020 and 5784 chapters, December 2026) keeps its id, but
  /// favorites saved before the move hold it as a tag. Its classes are found
  /// under the id either way ([_buildChildIndex]).
  NavigationTag? _tag(String id) {
    final tag = _parsed.navTags[id];
    if (tag != null) return tag;
    final series = _parsed.series[id];
    if (series == null) return null;
    return NavigationTag(
      id: series.id,
      title: series.title,
      parentId: series.parentId,
      displayOrder: series.displayOrder,
      extra: series.extra,
    );
  }

  @override
  Future<HomeData> getHomeData() async {
    return HomeData(topLevelItems: _parsed.topLevelItems);
  }

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) async {
    switch (target) {
      case NavigationTagUserTarget(:final id):
        return _childIndex[id] ?? [];
      case MetaTagUserTarget():
        throw ArgumentError('Meta tags are not used in this data source');
      default:
        throw ArgumentError('getChildren only accepts navigationTag targets');
    }
  }

  @override
  Future<List<NavigationCrumb>> resolveTags(List<UserTarget> targets) async {
    return targets.map((target) {
      switch (target) {
        case NavigationTagUserTarget(:final id):
          final tag = _tag(id);
          if (tag == null) throw ArgumentError('Unknown nav tag: $id');
          return NavigationCrumb(target: NavigationChild.subTag(tag));
        case SeriesUserTarget(:final id):
          final s = _parsed.series[id];
          if (s == null) throw ArgumentError('Unknown series: $id');
          return NavigationCrumb(target: NavigationChild.series(s));
        default:
          throw ArgumentError(
            'resolveTags only accepts navigationTag or series targets',
          );
      }
    }).toList();
  }

  @override
  Future<Lecture> getLecture(String lectureId) async {
    final lecture = _parsed.lectures[lectureId];
    if (lecture == null) {
      throw ContentNotFoundException(kind: 'lecture', id: lectureId);
    }
    return lecture;
  }

  @override
  Future<Series> getSeries(String seriesId) async {
    final s = _parsed.series[seriesId];
    if (s == null) throw ContentNotFoundException(kind: 'series', id: seriesId);
    return s;
  }

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) async {
    final s = await getSeries(seriesId);
    return s.lectureRefs.map((id) => _parsed.lectures[id]!).toList();
  }

  @override
  Future<NavigationTag> getNavigationTag(String id) async {
    final tag = _tag(id);
    if (tag == null) {
      throw ContentNotFoundException(kind: 'navigationTag', id: id);
    }
    return tag;
  }

  @override
  Future<MetaTag> getMetaTag(String id) async {
    throw ArgumentError('Meta tags are not used in this data source');
  }
}
