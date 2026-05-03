import 'lecture.dart';
import 'meta_tag.dart';
import 'navigation_child.dart';
import 'navigation_crumb.dart';
import 'navigation_tag.dart';
import 'series.dart';
import 'top_level.dart';
import 'user_target.dart';

abstract interface class ContentDataSource {
  Future<HomeData> getHomeData();
  Future<List<NavigationChild>> getChildren(UserTarget target);
  Future<List<NavigationCrumb>> resolveTags(List<UserTarget> targets);
  Future<Lecture> getLecture(String lectureId);
  Future<Series> getSeries(String seriesId);
  Future<List<Lecture>> getSeriesLectures(String seriesId);
  Future<NavigationTag> getNavigationTag(String id);
  Future<MetaTag> getMetaTag(String id);
}
