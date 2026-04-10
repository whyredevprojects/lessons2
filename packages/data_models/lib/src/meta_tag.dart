import 'package:freezed_annotation/freezed_annotation.dart';

part 'meta_tag.freezed.dart';
part 'meta_tag.g.dart';

@freezed
abstract class MetaTag with _$MetaTag {
  const factory MetaTag({
    required String id,
    required String title,
    String? subtitle,
    String? description,
    required String category,
  }) = _MetaTag;

  factory MetaTag.fromJson(Map<String, dynamic> json) =>
      _$MetaTagFromJson(json);
}
