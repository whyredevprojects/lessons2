// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_representation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MediaRepresentationImpl _$$MediaRepresentationImplFromJson(
  Map<String, dynamic> json,
) => _$MediaRepresentationImpl(
  id: json['id'] as String,
  url: json['url'] as String,
  type: json['type'] as String,
  codec: json['codec'] as String?,
  qualityLabel: json['qualityLabel'] as String?,
  fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt(),
);

Map<String, dynamic> _$$MediaRepresentationImplToJson(
  _$MediaRepresentationImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'url': instance.url,
  'type': instance.type,
  'codec': instance.codec,
  'qualityLabel': instance.qualityLabel,
  'fileSizeBytes': instance.fileSizeBytes,
};
