// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lecture.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Lecture _$LectureFromJson(Map<String, dynamic> json) => _Lecture(
  id: json['id'] as String,
  title: json['title'] as String,
  subtitle: json['subtitle'] as String?,
  description: json['description'] as String?,
  durationSeconds: (json['durationSeconds'] as num).toDouble(),
  representations:
      (json['representations'] as List<dynamic>?)
          ?.map((e) => MediaRepresentation.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  resources:
      (json['resources'] as List<dynamic>?)
          ?.map((e) => Resource.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  parentId: json['parentId'] as String?,
  displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
  metaTagIds:
      (json['metaTagIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  extra: json['extra'] as bool? ?? false,
);

Map<String, dynamic> _$LectureToJson(_Lecture instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'subtitle': instance.subtitle,
  'description': instance.description,
  'durationSeconds': instance.durationSeconds,
  'representations': instance.representations,
  'resources': instance.resources,
  'parentId': instance.parentId,
  'displayOrder': instance.displayOrder,
  'metaTagIds': instance.metaTagIds,
  'extra': instance.extra,
};
