import 'package:freezed_annotation/freezed_annotation.dart';

import 'media_representation.dart';
import 'parent_ref.dart';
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
    @Default([]) List<ParentRef> navigationTags,
    @Default([]) List<String> metaTagIds,
  }) = _Lecture;

  factory Lecture.fromJson(Map<String, dynamic> json) =>
      _$LectureFromJson(json);
}
