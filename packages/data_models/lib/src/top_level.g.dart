// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'top_level.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$NavigationTagTargetImpl _$$NavigationTagTargetImplFromJson(
  Map<String, dynamic> json,
) => _$NavigationTagTargetImpl(
  json['tagId'] as String,
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$$NavigationTagTargetImplToJson(
  _$NavigationTagTargetImpl instance,
) => <String, dynamic>{'tagId': instance.tagId, 'runtimeType': instance.$type};

_$MetaTagTargetImpl _$$MetaTagTargetImplFromJson(Map<String, dynamic> json) =>
    _$MetaTagTargetImpl(
      json['tagId'] as String,
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$$MetaTagTargetImplToJson(_$MetaTagTargetImpl instance) =>
    <String, dynamic>{'tagId': instance.tagId, 'runtimeType': instance.$type};

_$TopLevelItemImpl _$$TopLevelItemImplFromJson(Map<String, dynamic> json) =>
    _$TopLevelItemImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      imageUrl: json['imageUrl'] as String?,
      target: TopLevelTarget.fromJson(json['target'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$TopLevelItemImplToJson(_$TopLevelItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'imageUrl': instance.imageUrl,
      'target': instance.target,
    };

_$HomeDataImpl _$$HomeDataImplFromJson(Map<String, dynamic> json) =>
    _$HomeDataImpl(
      heroImageUrl: json['heroImageUrl'] as String?,
      topLevelItems:
          (json['topLevelItems'] as List<dynamic>?)
              ?.map((e) => TopLevelItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$HomeDataImplToJson(_$HomeDataImpl instance) =>
    <String, dynamic>{
      'heroImageUrl': instance.heroImageUrl,
      'topLevelItems': instance.topLevelItems,
    };
