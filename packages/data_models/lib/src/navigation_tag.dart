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

    /// Reachable, but not offered by default: lists show it behind a
    /// "More" group. Set on the marked item itself and never inherited; an
    /// item under a marked ancestor is extra too ("effectively extra", which
    /// `app_core` derives by walking the `parentId` chain).
    @Default(false) bool extra,
  }) = _NavigationTag;

  factory NavigationTag.fromJson(Map<String, dynamic> json) =>
      _$NavigationTagFromJson(json);
}
