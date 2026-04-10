import 'lecture.dart';
import 'navigation_child.dart';
import 'navigation_crumb.dart';
import 'series.dart';
import 'top_level.dart';

abstract interface class ContentDataSource {
  Future<HomeData> getHomeData();
  Future<List<NavigationChild>> getChildren(String tagId);
  Future<List<NavigationCrumb>> resolveTags(List<String> tagIds);
  Future<Lecture> getLecture(String lectureId);
  Future<Series> getSeries(String seriesId);
  Future<List<Lecture>> getSeriesLectures(String seriesId);
}
