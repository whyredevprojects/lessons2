import 'content_area.dart';
import 'top_level.dart';

/// The workspace's one rule for which home tiles an area shows.
extension HomeAreas on HomeData {
  /// The area to browse for the saved choice [areaId]: that area, or the
  /// only one there is. Null when the catalog has no areas, and when the
  /// listener has yet to choose (nothing saved, or an area since removed).
  ContentArea? areaFor(String? areaId) {
    if (areas.length == 1) return areas.single;
    for (final area in areas) {
      if (area.id == areaId) return area;
    }
    return null;
  }

  /// Every home tile, of every area: for what covers the whole catalog
  /// whichever area is chosen (progress).
  Iterable<TopLevelItem> get allTopLevelItems =>
      topLevelItems.followedBy(areas.expand((a) => a.topLevelItems));
}
