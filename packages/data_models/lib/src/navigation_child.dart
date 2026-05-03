import 'package:freezed_annotation/freezed_annotation.dart';

import 'lecture.dart';
import 'meta_tag.dart';
import 'navigation_tag.dart';
import 'series.dart';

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
}
