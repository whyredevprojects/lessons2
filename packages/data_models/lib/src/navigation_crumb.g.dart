// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'navigation_crumb.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NavigationCrumb _$NavigationCrumbFromJson(Map<String, dynamic> json) =>
    _NavigationCrumb(
      title: json['title'] as String,
      target:
          NavigationChild.fromJson(json['target'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$NavigationCrumbToJson(_NavigationCrumb instance) =>
    <String, dynamic>{
      'title': instance.title,
      'target': instance.target,
    };
