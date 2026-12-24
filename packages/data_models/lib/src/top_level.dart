import 'package:freezed_annotation/freezed_annotation.dart';

import 'content_area.dart';

part 'top_level.freezed.dart';
part 'top_level.g.dart';

@freezed
sealed class TopLevelTarget with _$TopLevelTarget {
  const factory TopLevelTarget.navigationTag(String tagId) =
      NavigationTagTarget;
  const factory TopLevelTarget.metaTag(String tagId) = MetaTagTarget;

  factory TopLevelTarget.fromJson(Map<String, dynamic> json) =>
      _$TopLevelTargetFromJson(json);
}

@freezed
abstract class TopLevelItem with _$TopLevelItem {
  const factory TopLevelItem({
    required String id,
    required String title,
    String? imageUrl,
    required TopLevelTarget target,

    /// Reachable, but not offered by default: the home list shows this tile
    /// behind a "More" group. Literal, like the content models' own flag;
    /// the tag a tile targets carries its own `extra` too, which is what
    /// everything else (autoplay, progress, extra-content notices) reads.
    @Default(false) bool extra,
  }) = _TopLevelItem;

  factory TopLevelItem.fromJson(Map<String, dynamic> json) =>
      _$TopLevelItemFromJson(json);
}

@freezed
abstract class HomeData with _$HomeData {
  const factory HomeData({
    String? heroImageUrl,

    /// The home tiles of a catalog without [areas].
    @Default([]) List<TopLevelItem> topLevelItems,

    /// The areas to choose from, each with its own tiles; empty for a
    /// catalog that has none.
    @Default([]) List<ContentArea> areas,
  }) = _HomeData;

  factory HomeData.fromJson(Map<String, dynamic> json) =>
      _$HomeDataFromJson(json);
}
