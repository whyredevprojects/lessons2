// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'navigation_tag.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NavigationTag _$NavigationTagFromJson(Map<String, dynamic> json) =>
    _NavigationTag(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String?,
      description: json['description'] as String?,
      parentId: json['parentId'] as String?,
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
      extra: json['extra'] as bool? ?? false,
    );

Map<String, dynamic> _$NavigationTagToJson(_NavigationTag instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'description': instance.description,
      'parentId': instance.parentId,
      'displayOrder': instance.displayOrder,
      'extra': instance.extra,
    };
