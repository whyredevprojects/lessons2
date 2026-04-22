// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'navigation_child.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubTagChild _$SubTagChildFromJson(Map<String, dynamic> json) => SubTagChild(
  NavigationTag.fromJson(json['tag'] as Map<String, dynamic>),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$SubTagChildToJson(SubTagChild instance) =>
    <String, dynamic>{'tag': instance.tag, 'runtimeType': instance.$type};

LectureChild _$LectureChildFromJson(Map<String, dynamic> json) => LectureChild(
  Lecture.fromJson(json['lecture'] as Map<String, dynamic>),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$LectureChildToJson(LectureChild instance) =>
    <String, dynamic>{
      'lecture': instance.lecture,
      'runtimeType': instance.$type,
    };

SeriesChild _$SeriesChildFromJson(Map<String, dynamic> json) => SeriesChild(
  Series.fromJson(json['series'] as Map<String, dynamic>),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$SeriesChildToJson(SeriesChild instance) =>
    <String, dynamic>{'series': instance.series, 'runtimeType': instance.$type};

MetaTagChild _$MetaTagChildFromJson(Map<String, dynamic> json) => MetaTagChild(
  MetaTag.fromJson(json['tag'] as Map<String, dynamic>),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$MetaTagChildToJson(MetaTagChild instance) =>
    <String, dynamic>{'tag': instance.tag, 'runtimeType': instance.$type};
