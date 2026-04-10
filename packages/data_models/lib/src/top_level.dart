import 'package:freezed_annotation/freezed_annotation.dart';

part 'top_level.freezed.dart';
part 'top_level.g.dart';

@Freezed()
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
  }) = _TopLevelItem;

  factory TopLevelItem.fromJson(Map<String, dynamic> json) =>
      _$TopLevelItemFromJson(json);
}

@freezed
abstract class HomeData with _$HomeData {
  const factory HomeData({
    String? heroImageUrl,
    @Default([]) List<TopLevelItem> topLevelItems,
  }) = _HomeData;

  factory HomeData.fromJson(Map<String, dynamic> json) =>
      _$HomeDataFromJson(json);
}
