// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meta_tag.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MetaTag _$MetaTagFromJson(Map<String, dynamic> json) => _MetaTag(
  id: json['id'] as String,
  title: json['title'] as String,
  subtitle: json['subtitle'] as String?,
  description: json['description'] as String?,
  category: json['category'] as String,
);

Map<String, dynamic> _$MetaTagToJson(_MetaTag instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'subtitle': instance.subtitle,
  'description': instance.description,
  'category': instance.category,
};
