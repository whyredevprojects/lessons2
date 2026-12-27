import 'package:freezed_annotation/freezed_annotation.dart';

import 'lecture.dart';
import 'meta_tag.dart';
import 'navigation_tag.dart';
import 'series.dart';
import 'user_target.dart';

part 'navigation_child.freezed.dart';
part 'navigation_child.g.dart';

@freezed
sealed class NavigationChild with _$NavigationChild {
  const NavigationChild._();

  const factory NavigationChild.subTag(NavigationTag tag) = SubTagChild;
  const factory NavigationChild.lecture(Lecture lecture) = LectureChild;
  const factory NavigationChild.series(Series series) = SeriesChild;
  const factory NavigationChild.metaTag(MetaTag tag) = MetaTagChild;

  factory NavigationChild.fromJson(Map<String, dynamic> json) =>
      _$NavigationChildFromJson(json);

  String get title => switch (this) {
    SubTagChild(:final tag) => tag.title,
    LectureChild(:final lecture) => lecture.title,
    SeriesChild(:final series) => series.title,
    MetaTagChild(:final tag) => tag.title,
  };

  UserTarget get target => switch (this) {
    SubTagChild(:final tag) => UserTarget.navigationTag(tag.id),
    LectureChild(:final lecture) => UserTarget.lecture(lecture.id),
    SeriesChild(:final series) => UserTarget.series(series.id),
    MetaTagChild(:final tag) => UserTarget.metaTag(tag.id),
  };

  /// The wrapped item's own (literal) `extra` flag; a meta tag is never
  /// extra. Inside a list whose owner is not extra this is also whether the
  /// child is effectively extra (extras are never nested).
  bool get extra => switch (this) {
    SubTagChild(:final tag) => tag.extra,
    LectureChild(:final lecture) => lecture.extra,
    SeriesChild(:final series) => series.extra,
    MetaTagChild() => false,
  };
}
