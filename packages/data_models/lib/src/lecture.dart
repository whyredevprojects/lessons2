import 'package:freezed_annotation/freezed_annotation.dart';

import 'media_representation.dart';
import 'resource.dart';

part 'lecture.freezed.dart';
part 'lecture.g.dart';

@freezed
abstract class Lecture with _$Lecture {
  const factory Lecture({
    required String id,
    required String title,
    String? subtitle,
    String? description,
    required double durationSeconds,
    @Default([]) List<MediaRepresentation> representations,
    @Default([]) List<Resource> resources,
    String? parentId,
    @Default(0) int displayOrder,
    @Default([]) List<String> metaTagIds,

    /// Reachable, but not offered by default: lists show it behind a
    /// "More" group. Set on the marked item itself and never inherited; an
    /// item under a marked ancestor is extra too ("effectively extra", which
    /// `app_core` derives by walking the `parentId` chain).
    @Default(false) bool extra,
  }) = _Lecture;

  factory Lecture.fromJson(Map<String, dynamic> json) =>
      _$LectureFromJson(json);
}
