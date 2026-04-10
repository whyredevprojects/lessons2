// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lecture.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LectureImpl _$$LectureImplFromJson(Map<String, dynamic> json) =>
    _$LectureImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String?,
      description: json['description'] as String?,
      durationSeconds: (json['durationSeconds'] as num).toInt(),
      representations:
          (json['representations'] as List<dynamic>?)
              ?.map(
                (e) => MediaRepresentation.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      resources:
          (json['resources'] as List<dynamic>?)
              ?.map((e) => Resource.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      navigationTags:
          (json['navigationTags'] as List<dynamic>?)
              ?.map((e) => ParentRef.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      metaTagIds:
          (json['metaTagIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$LectureImplToJson(_$LectureImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'description': instance.description,
      'durationSeconds': instance.durationSeconds,
      'representations': instance.representations,
      'resources': instance.resources,
      'navigationTags': instance.navigationTags,
      'metaTagIds': instance.metaTagIds,
    };
