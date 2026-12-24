// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'top_level.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NavigationTagTarget _$NavigationTagTargetFromJson(Map<String, dynamic> json) =>
    NavigationTagTarget(
      json['tagId'] as String,
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$NavigationTagTargetToJson(
  NavigationTagTarget instance,
) => <String, dynamic>{'tagId': instance.tagId, 'runtimeType': instance.$type};

MetaTagTarget _$MetaTagTargetFromJson(Map<String, dynamic> json) =>
    MetaTagTarget(
      json['tagId'] as String,
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$MetaTagTargetToJson(MetaTagTarget instance) =>
    <String, dynamic>{'tagId': instance.tagId, 'runtimeType': instance.$type};

_TopLevelItem _$TopLevelItemFromJson(Map<String, dynamic> json) =>
    _TopLevelItem(
      id: json['id'] as String,
      title: json['title'] as String,
      imageUrl: json['imageUrl'] as String?,
      target: TopLevelTarget.fromJson(json['target'] as Map<String, dynamic>),
      extra: json['extra'] as bool? ?? false,
    );

Map<String, dynamic> _$TopLevelItemToJson(_TopLevelItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'imageUrl': instance.imageUrl,
      'target': instance.target,
      'extra': instance.extra,
    };

_HomeData _$HomeDataFromJson(Map<String, dynamic> json) => _HomeData(
  heroImageUrl: json['heroImageUrl'] as String?,
  topLevelItems:
      (json['topLevelItems'] as List<dynamic>?)
          ?.map((e) => TopLevelItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  areas:
      (json['areas'] as List<dynamic>?)
          ?.map((e) => ContentArea.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$HomeDataToJson(_HomeData instance) => <String, dynamic>{
  'heroImageUrl': instance.heroImageUrl,
  'topLevelItems': instance.topLevelItems,
  'areas': instance.areas,
};
