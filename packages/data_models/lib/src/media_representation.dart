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

    /// Which version of the recording this is, when a lecture has more than
    /// one (its sound cleaned up, say), by an id the app chooses. Null for
    /// the original. Every version runs to the same clock, so a time in one
    /// is the same moment in the others.
    String? version,
  }) = _MediaRepresentation;

  factory MediaRepresentation.fromJson(Map<String, dynamic> json) =>
      _$MediaRepresentationFromJson(json);
}
