import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_target.freezed.dart';
part 'user_target.g.dart';

@freezed
sealed class UserTarget with _$UserTarget {
  const factory UserTarget.lecture(String id) = LectureUserTarget;
  const factory UserTarget.series(String id) = SeriesUserTarget;
  const factory UserTarget.navigationTag(String id) = NavigationTagUserTarget;
  const factory UserTarget.metaTag(String id) = MetaTagUserTarget;

  const UserTarget._();

  factory UserTarget.fromJson(Map<String, dynamic> json) =>
      _$UserTargetFromJson(json);

  factory UserTarget.parseKey(String key) {
    final sep = key.indexOf(':');
    if (sep <= 0) {
      throw FormatException('Invalid UserTarget key: "$key"');
    }
    final prefix = key.substring(0, sep);
    final id = key.substring(sep + 1);
    return switch (prefix) {
      'lecture' => UserTarget.lecture(id),
      'series' => UserTarget.series(id),
      'nav' => UserTarget.navigationTag(id),
      'meta' => UserTarget.metaTag(id),
      _ => throw FormatException('Unknown UserTarget prefix: "$prefix"'),
    };
  }

  String get key => switch (this) {
    LectureUserTarget(:final id) => 'lecture:$id',
    SeriesUserTarget(:final id) => 'series:$id',
    NavigationTagUserTarget(:final id) => 'nav:$id',
    MetaTagUserTarget(:final id) => 'meta:$id',
  };
}
