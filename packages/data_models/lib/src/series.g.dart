// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'series.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SeriesImpl _$$SeriesImplFromJson(Map<String, dynamic> json) => _$SeriesImpl(
  id: json['id'] as String,
  title: json['title'] as String,
  subtitle: json['subtitle'] as String?,
  description: json['description'] as String?,
  lectureRefs:
      (json['lectureRefs'] as List<dynamic>?)
          ?.map((e) => e as String)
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

Map<String, dynamic> _$$SeriesImplToJson(_$SeriesImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'description': instance.description,
      'lectureRefs': instance.lectureRefs,
      'navigationTags': instance.navigationTags,
      'metaTagIds': instance.metaTagIds,
    };
