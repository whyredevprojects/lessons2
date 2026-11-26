// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'series.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Series _$SeriesFromJson(Map<String, dynamic> json) => _Series(
  id: json['id'] as String,
  title: json['title'] as String,
  subtitle: json['subtitle'] as String?,
  description: json['description'] as String?,
  lectureRefs:
      (json['lectureRefs'] as List<dynamic>?)
          ?.map((e) => e as String)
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

Map<String, dynamic> _$SeriesToJson(_Series instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'subtitle': instance.subtitle,
  'description': instance.description,
  'lectureRefs': instance.lectureRefs,
  'parentId': instance.parentId,
  'displayOrder': instance.displayOrder,
  'metaTagIds': instance.metaTagIds,
  'extra': instance.extra,
};
