// Regression guard for persisted IDs.
//
// fixtures/legacy_ids.json is a frozen dump of every ID (and the CDN object
// each lecture pointed at) produced by the retired data.txt parser on the
// data.txt shipped in commit d592abd. Favorites, recents, playback positions
// and downloads are stored against these IDs, so every one of them must still
// be produced, byte-identical, from the bundled catalog snapshot.
//
// Adding content is fine. Removing or renaming an entry here breaks users'
// saved state; only do it deliberately. If a file legitimately moves on the
// CDN, update its path in the fixture in the same change.
//
// One substitution is allowed without touching the fixture: the sections
// repo's back-channel editor uploads `<stem> (edited).mp3` next to the
// original (same duration, so saved positions and alignment times hold) and
// points the same lecture ID at it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud/shaar_hayichud.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import 'bundled_snapshot.dart';

void main() {
  final legacy = jsonDecode(
    File('test/fixtures/legacy_ids.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final content = ShaarHayichudContent.fromCatalog(
    parseCatalog(readBundledSnapshot('catalog.json')),
  );

  test('top-level item IDs are unchanged and in the same order', () {
    final ids = content.topLevelItems.map((t) => t.id).toList();
    final legacyIds = (legacy['topLevelItems'] as List).cast<String>();
    expect(ids.where(legacyIds.contains).toList(), legacyIds);
  });

  test('every legacy nav tag ID still exists as a nav tag', () {
    for (final id in (legacy['navTags'] as List).cast<String>()) {
      expect(content.navTags, contains(id));
    }
  });

  test('every legacy series ID still exists as a series', () {
    for (final id in (legacy['series'] as List).cast<String>()) {
      expect(content.series, contains(id));
    }
  });

  test('every legacy lecture ID exists and points at the same CDN object', () {
    final lectures = (legacy['lectures'] as Map).cast<String, String>();
    expect(lectures, hasLength(371));
    for (final MapEntry(key: id, value: path) in lectures.entries) {
      final lecture = content.lectures[id];
      expect(lecture, isNotNull, reason: 'missing lecture "$id"');
      final media = lecture!.representations.single;
      expect(media.id, '${id}_audio');
      // Encoding may differ (the old parser encoded "/" in folders as %2F),
      // but the decoded path must name the same object.
      final actual = Uri.decodeComponent(Uri.parse(media.url).path);
      expect(actual, anyOf(path, _edited(path)), reason: id);
    }
  });
}

/// [path] with ` (edited)` before its extension: `a/b.mp3` -> `a/b (edited).mp3`.
String _edited(String path) {
  final dot = path.lastIndexOf('.');
  return dot < 0
      ? '$path (edited)'
      : '${path.substring(0, dot)} (edited)${path.substring(dot)}';
}
