import 'package:freezed_annotation/freezed_annotation.dart';

import 'parent_ref.dart';

part 'series.freezed.dart';
part 'series.g.dart';

@freezed
abstract class Series with _$Series {
  const factory Series({
    required String id,
    required String title,
    String? subtitle,
    String? description,
    @Default([]) List<String> lectureRefs,
    @Default([]) List<ParentRef> navigationTags,
    @Default([]) List<String> metaTagIds,
  }) = _Series;

  factory Series.fromJson(Map<String, dynamic> json) => _$SeriesFromJson(json);
}
