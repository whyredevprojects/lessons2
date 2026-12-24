import 'package:freezed_annotation/freezed_annotation.dart';

import 'top_level.dart';

part 'content_area.freezed.dart';
part 'content_area.g.dart';

/// A part of the catalog a listener chooses to browse (the classes in one
/// language, say): a named set of home tiles, not a separate catalog. Every
/// area's items live in the one content tree, so an id saved in one area
/// (a favorite, a recent) resolves whichever area is chosen.
@freezed
abstract class ContentArea with _$ContentArea {
  const factory ContentArea({
    /// Stored on the device as the listener's choice: never rename one.
    required String id,
    required String title,
    @Default([]) List<TopLevelItem> topLevelItems,
  }) = _ContentArea;

  factory ContentArea.fromJson(Map<String, dynamic> json) =>
      _$ContentAreaFromJson(json);
}
