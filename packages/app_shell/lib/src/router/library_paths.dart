import 'package:data_models/data_models.dart';

/// The lecture library's locations. Build every link to a library page
/// here: ids are catalog values (real ones are file names such as
/// "28 - Chap- 12-5- Tzimtzum-Reshimu (M).mp3") and are encoded as one path
/// segment, so spaces, `/`, `?`, `#` and `%` reach the page unchanged
/// (go_router decodes path parameters).
abstract final class LibraryPaths {
  /// The catalog's top level, the library tab's root.
  static const home = '/';
  static const recents = '/recents';

  static String lecture(String id) => _at('lecture', id);
  static String series(String id) => _at('series', id);
  static String navigationTag(String id) => _at('nav', id);
  static String metaTag(String id) => _at('meta', id);

  /// [at]: a time in a class that its page offers to play from.
  static String target(UserTarget target, {Duration? at}) => switch (target) {
    LectureUserTarget(:final id) =>
      at == null ? lecture(id) : '${lecture(id)}?t=${at.inSeconds}',
    SeriesUserTarget(:final id) => series(id),
    NavigationTagUserTarget(:final id) => navigationTag(id),
    MetaTagUserTarget(:final id) => metaTag(id),
  };

  static String child(NavigationChild child) => switch (child) {
    SubTagChild(:final tag) => navigationTag(tag.id),
    LectureChild(:final lecture) => LibraryPaths.lecture(lecture.id),
    SeriesChild(:final series) => LibraryPaths.series(series.id),
    MetaTagChild(:final tag) => metaTag(tag.id),
  };

  static String _at(String prefix, String id) =>
      '/$prefix/${Uri.encodeComponent(id)}';
}
