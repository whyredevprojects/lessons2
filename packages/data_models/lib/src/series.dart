import 'package:freezed_annotation/freezed_annotation.dart';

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
    String? parentId,
    @Default(0) int displayOrder,
    @Default([]) List<String> metaTagIds,

    /// Reachable, but not offered by default: lists show it behind a
    /// "More" group. Set on the marked item itself and never inherited; an
    /// item under a marked ancestor is extra too ("effectively extra", which
    /// `app_core` derives by walking the `parentId` chain).
    @Default(false) bool extra,
  }) = _Series;

  factory Series.fromJson(Map<String, dynamic> json) => _$SeriesFromJson(json);
}
