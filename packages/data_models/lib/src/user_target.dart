import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_target.freezed.dart';
part 'user_target.g.dart';

@Freezed()
sealed class UserTarget with _$UserTarget {
  const factory UserTarget.lecture(String id) = LectureUserTarget;
  const factory UserTarget.series(String id) = SeriesUserTarget;
  const factory UserTarget.navigationTag(String id) = NavigationTagUserTarget;
  const factory UserTarget.metaTag(String id) = MetaTagUserTarget;

  const UserTarget._();

  factory UserTarget.fromJson(Map<String, dynamic> json) =>
      _$UserTargetFromJson(json);

  String get key => switch (this) {
    LectureUserTarget(:final id) => 'lecture:$id',
    SeriesUserTarget(:final id) => 'series:$id',
    NavigationTagUserTarget(:final id) => 'nav:$id',
    MetaTagUserTarget(:final id) => 'meta:$id',
  };
}
