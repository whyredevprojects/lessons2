import 'package:freezed_annotation/freezed_annotation.dart';

part 'navigation_tag.freezed.dart';
part 'navigation_tag.g.dart';

@freezed
abstract class NavigationTag with _$NavigationTag {
  const factory NavigationTag({
    required String id,
    required String title,
    String? subtitle,
    String? description,
    String? parentId,
    @Default(0) int displayOrder,
  }) = _NavigationTag;

  factory NavigationTag.fromJson(Map<String, dynamic> json) =>
      _$NavigationTagFromJson(json);
}
