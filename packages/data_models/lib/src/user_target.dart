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

  String get key => map(
    lecture: (t) => 'lecture:${t.id}',
    series: (t) => 'series:${t.id}',
    navigationTag: (t) => 'nav:${t.id}',
    metaTag: (t) => 'meta:${t.id}',
  );
}
