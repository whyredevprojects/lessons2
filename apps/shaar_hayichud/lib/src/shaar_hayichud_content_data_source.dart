import 'package:data_models/data_models.dart';

import 'data_txt_parser.dart';

class ShaarHayichudContentDataSource implements ContentDataSource {
  ShaarHayichudContentDataSource(this._parsed);

  final ParsedContent _parsed;

  List<NavigationChild> _childrenOf(String tagId) {
    final children = <NavigationChild>[];

    for (final tag in _parsed.navTags.values) {
      for (final ref in tag.parentRefs) {
        if (ref.parentId == tagId) {
          children.add(NavigationChild.subTag(tag));
        }
      }
    }

    for (final lec in _parsed.lectures.values) {
      for (final ref in lec.navigationTags) {
        if (ref.parentId == tagId) {
          children.add(NavigationChild.lecture(lec));
        }
      }
    }

    for (final s in _parsed.series.values) {
      for (final ref in s.navigationTags) {
        if (ref.parentId == tagId) {
          children.add(NavigationChild.series(s));
        }
      }
    }

    children.sort((a, b) {
      final aOrder = _displayOrder(a, tagId);
      final bOrder = _displayOrder(b, tagId);
      return aOrder.compareTo(bOrder);
    });

    return children;
  }

  int _displayOrder(NavigationChild child, String parentTagId) {
    return switch (child) {
      SubTagChild(:final tag) =>
        tag.parentRefs
            .firstWhere((r) => r.parentId == parentTagId)
            .displayOrder,
      LectureChild(:final lecture) =>
        lecture.navigationTags
            .firstWhere((r) => r.parentId == parentTagId)
            .displayOrder,
      SeriesChild(:final series) =>
        series.navigationTags
            .firstWhere((r) => r.parentId == parentTagId)
            .displayOrder,
      MetaTagChild() => throw UnsupportedError(
        'MetaTag children are sorted by title, not parent order',
      ),
    };
  }

  @override
  Future<HomeData> getHomeData() async {
    return HomeData(topLevelItems: _parsed.topLevelItems);
  }

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) async {
    switch (target) {
      case NavigationTagUserTarget(:final id):
        return _childrenOf(id);
      case MetaTagUserTarget():
        throw ArgumentError('Meta tags are not used in this data source');
      default:
        throw ArgumentError(
          'getChildren only accepts navigationTag targets',
        );
    }
  }

  @override
  Future<List<NavigationCrumb>> resolveTags(List<UserTarget> targets) async {
    return targets.map((target) {
      switch (target) {
        case NavigationTagUserTarget(:final id):
          final tag = _parsed.navTags[id];
          if (tag == null) throw ArgumentError('Unknown nav tag: $id');
          return NavigationCrumb(
            title: tag.title,
            target: NavigationChild.subTag(tag),
          );
        case SeriesUserTarget(:final id):
          final s = _parsed.series[id];
          if (s == null) throw ArgumentError('Unknown series: $id');
          return NavigationCrumb(
            title: s.title,
            target: NavigationChild.series(s),
          );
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
    if (lecture == null) throw ArgumentError('Unknown lecture: $lectureId');
    return lecture;
  }

  @override
  Future<Series> getSeries(String seriesId) async {
    final s = _parsed.series[seriesId];
    if (s == null) throw ArgumentError('Unknown series: $seriesId');
    return s;
  }

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) async {
    final s = await getSeries(seriesId);
    return s.lectureRefs.map((id) => _parsed.lectures[id]!).toList();
  }
}
