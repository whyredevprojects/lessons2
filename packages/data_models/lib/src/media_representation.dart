import 'package:freezed_annotation/freezed_annotation.dart';

part 'media_representation.freezed.dart';
part 'media_representation.g.dart';

@freezed
abstract class MediaRepresentation with _$MediaRepresentation {
  const factory MediaRepresentation({
    required String id,
    required String url,
    required String type,
    String? codec,
    String? qualityLabel,
    int? fileSizeBytes,
  }) = _MediaRepresentation;

  factory MediaRepresentation.fromJson(Map<String, dynamic> json) =>
      _$MediaRepresentationFromJson(json);
}
