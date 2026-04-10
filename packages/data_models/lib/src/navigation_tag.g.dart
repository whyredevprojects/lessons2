// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'navigation_tag.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$NavigationTagImpl _$$NavigationTagImplFromJson(Map<String, dynamic> json) =>
    _$NavigationTagImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String?,
      description: json['description'] as String?,
      parentRefs:
          (json['parentRefs'] as List<dynamic>?)
              ?.map((e) => ParentRef.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$NavigationTagImplToJson(_$NavigationTagImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'description': instance.description,
      'parentRefs': instance.parentRefs,
    };
