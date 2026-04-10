// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parent_ref.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ParentRef _$ParentRefFromJson(Map<String, dynamic> json) => _ParentRef(
  parentId: json['parentId'] as String,
  displayOrder: (json['displayOrder'] as num).toInt(),
);

Map<String, dynamic> _$ParentRefToJson(_ParentRef instance) =>
    <String, dynamic>{
      'parentId': instance.parentId,
      'displayOrder': instance.displayOrder,
    };
