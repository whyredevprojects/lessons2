// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_representation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MediaRepresentation _$MediaRepresentationFromJson(Map<String, dynamic> json) =>
    _MediaRepresentation(
      id: json['id'] as String,
      url: json['url'] as String,
      type: json['type'] as String,
      codec: json['codec'] as String?,
      qualityLabel: json['qualityLabel'] as String?,
      fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt(),
      version: json['version'] as String?,
    );

Map<String, dynamic> _$MediaRepresentationToJson(
  _MediaRepresentation instance,
) => <String, dynamic>{
  'id': instance.id,
  'url': instance.url,
  'type': instance.type,
  'codec': instance.codec,
  'qualityLabel': instance.qualityLabel,
  'fileSizeBytes': instance.fileSizeBytes,
  'version': instance.version,
};
