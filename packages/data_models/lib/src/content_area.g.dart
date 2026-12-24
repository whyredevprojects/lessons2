// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_area.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ContentArea _$ContentAreaFromJson(Map<String, dynamic> json) => _ContentArea(
  id: json['id'] as String,
  title: json['title'] as String,
  topLevelItems:
      (json['topLevelItems'] as List<dynamic>?)
          ?.map((e) => TopLevelItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$ContentAreaToJson(_ContentArea instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'topLevelItems': instance.topLevelItems,
    };
