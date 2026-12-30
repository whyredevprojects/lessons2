import 'dart:convert';

import 'package:data_models/data_models.dart';
import 'package:l10n/l10n.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

/// The app's in-memory content tree, mapped from the published v1 catalog
/// (`https://www.shaarhayichudresources.com/data/v1/catalog.json`).
///
/// ID contract: favorites, recents, playback positions and downloads are
/// persisted against these IDs, so the mapping must not invent or rewrite
/// them. Catalog section IDs are used as-is for nav tags and series, top-level
/// items are `top_<id>`, and lecture IDs are the catalog lecture ID (which
/// defaults to the filename). `test/legacy_id_parity_test.dart` guards this.
class ShaarHayichudContent {
  const ShaarHayichudContent({
    required this.navTags,
    required this.series,
    required this.lectures,
    required this.topLevelItems,
  });

  /// Maps the text of a published `catalog.json`; see [fromCatalog].
  ///
  /// Throws if it is not a valid catalog.
  factory ShaarHayichudContent.parse(String body) =>
      ShaarHayichudContent.fromCatalog(
        parseCatalog(body),
        hiddenSeriesIds: _hiddenSeriesIds(body),
      );

  /// The series marked `hidden`, read from the JSON because the catalog
  /// models drop the flag before shaar_hayichud_data 2.3.0 (`isHidden`).
  static Set<String> _hiddenSeriesIds(String body) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    return {
      for (final s in (json['series'] as List).cast<Map<String, dynamic>>())
        if (s['hidden'] == true) s['id'] as String,
    };
  }

  /// Maps a catalog into nav tags (`#` / `##`), series (`###`) and lectures.
  ///
  /// The catalog's `extra` flag is carried onto the marked node only, as in
  /// the catalog; app_core derives that its descendants are extra too.
  ///
  /// [hiddenSeriesIds] are left out of [topLevelItems] only: a newer or edited
  /// recording replaces them, but what a listener saved from one still opens.
  ///
  /// Throws [FormatException] if the catalog violates the structure the app
  /// relies on (unknown nesting, duplicate IDs), so a bad network copy can be
  /// rejected in favour of the bundled snapshot.
  factory ShaarHayichudContent.fromCatalog(
    Catalog catalog, {
    Set<String> hiddenSeriesIds = const {},
  }) {
    final navTags = <String, NavigationTag>{};
    final seriesMap = <String, Series>{};
    final lectures = <String, Lecture>{};
    final topLevelItems = <TopLevelItem>[];

    void claimSectionId(String id) {
      if (navTags.containsKey(id) || seriesMap.containsKey(id)) {
        throw FormatException('Duplicate section id "$id" in catalog');
      }
    }

    Lecture addLecture(CatalogLecture l, String parentId) {
      if (lectures.containsKey(l.id)) {
        throw FormatException('Duplicate lecture id "${l.id}" in catalog');
      }
      final lecture = Lecture(
        id: l.id,
        title: directed(l.title),
        durationSeconds: l.durationSeconds ?? 0,
        representations: [
          MediaRepresentation(id: '${l.id}_audio', url: l.url, type: 'audio'),
        ],
        parentId: parentId,
        displayOrder: l.displayOrder,
        extra: l.isExtra,
      );
      lectures[l.id] = lecture;
      return lecture;
    }

    void addSeries(CatalogSection s, String parentId) {
      claimSectionId(s.id);
      final refs = <String>[];
      for (final item in s.items) {
        switch (item) {
          case CatalogLecture():
            refs.add(addLecture(item, s.id).id);
          case CatalogSection():
            throw FormatException(
              'Series "${s.id}" contains section "${item.id}"; '
              'level-3 sections may only contain lectures',
            );
        }
      }
      seriesMap[s.id] = Series(
        id: s.id,
        title: directed(s.title),
        lectureRefs: refs,
        parentId: parentId,
        displayOrder: s.displayOrder,
        extra: s.isExtra,
      );
    }

    void addTagChildren(CatalogSection tag, {required bool allowSubTags}) {
      for (final item in tag.items) {
        switch (item) {
          case CatalogLecture():
            addLecture(item, tag.id);
          case CatalogSection(level: 3):
            addSeries(item, tag.id);
          case CatalogSection(level: 2) when allowSubTags:
            claimSectionId(item.id);
            navTags[item.id] = NavigationTag(
              id: item.id,
              title: directed(item.title),
              parentId: tag.id,
              displayOrder: item.displayOrder,
              extra: item.isExtra,
            );
            addTagChildren(item, allowSubTags: false);
          case CatalogSection():
            throw FormatException(
              'Section "${item.id}" (level ${item.level}) cannot sit under '
              'section "${tag.id}" (level ${tag.level})',
            );
        }
      }
    }

    for (final top in catalog.series) {
      if (top.level != 1) {
        throw FormatException(
          'Top-level section "${top.id}" has level ${top.level}, expected 1',
        );
      }
      claimSectionId(top.id);
      navTags[top.id] = NavigationTag(
        id: top.id,
        title: directed(top.title),
        extra: top.isExtra,
      );
      addTagChildren(top, allowSubTags: true);
      if (hiddenSeriesIds.contains(top.id)) continue;
      // The home list sees only the tile's flag, so a top-level extra marks
      // both the tile and the tag it opens.
      topLevelItems.add(
        TopLevelItem(
          id: 'top_${top.id}',
          title: directed(top.title),
          target: TopLevelTarget.navigationTag(top.id),
          extra: top.isExtra,
        ),
      );
    }

    return ShaarHayichudContent(
      navTags: navTags,
      series: seriesMap,
      lectures: lectures,
      topLevelItems: topLevelItems,
    );
  }

  final Map<String, NavigationTag> navTags;
  final Map<String, Series> series;
  final Map<String, Lecture> lectures;
  final List<TopLevelItem> topLevelItems;
}
