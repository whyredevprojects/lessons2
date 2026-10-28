// One-time migration check: runs the old data.txt parser and the new catalog
// mapping side by side. Deleted together with the old parser; the frozen
// fixture in legacy_id_parity_test.dart keeps guarding the IDs afterwards.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud/src/data_txt_parser.dart';
import 'package:shaar_hayichud/src/shaar_hayichud_content.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

void main() {
  final old = DataTxtParser().parseContent(
    File('assets/data.txt').readAsLinesSync(),
  );
  final neu = ShaarHayichudContent.fromCatalog(
    parseCatalog(File('assets/catalog.json').readAsStringSync()),
  );
  String path(String url) => Uri.decodeComponent(Uri.parse(url).path);

  test('same IDs everywhere', () {
    expect(
      neu.topLevelItems.map((t) => t.id).toList(),
      old.topLevelItems.map((t) => t.id).toList(),
    );
    expect(neu.navTags.keys.toSet(), old.navTags.keys.toSet());
    expect(neu.series.keys.toSet(), old.series.keys.toSet());
    expect(neu.lectures.keys.toSet(), old.lectures.keys.toSet());
  });

  test('same structure, order and titles for sections', () {
    for (final id in old.navTags.keys) {
      final (o, n) = (old.navTags[id]!, neu.navTags[id]!);
      expect(
        (n.title, n.parentId, n.displayOrder),
        (o.title, o.parentId, o.displayOrder),
        reason: 'nav $id',
      );
    }
    for (final id in old.series.keys) {
      final (o, n) = (old.series[id]!, neu.series[id]!);
      expect(
        (n.title, n.parentId, n.displayOrder),
        (o.title, o.parentId, o.displayOrder),
        reason: 'series $id',
      );
      // The old list had one duplicated file (003 Tape016-Side2-Ch10.mp3),
      // removed in the catalog.
      expect(
        n.lectureRefs,
        o.lectureRefs.toSet().toList(),
        reason: 'series $id',
      );
    }
  });

  test('lectures: same parent, duration and CDN object', () {
    for (final id in old.lectures.keys) {
      final (o, n) = (old.lectures[id]!, neu.lectures[id]!);
      expect(n.parentId, o.parentId, reason: id);
      expect(n.durationSeconds, o.durationSeconds, reason: id);
      expect(n.representations.single.id, o.representations.single.id);
      expect(
        path(n.representations.single.url),
        path(o.representations.single.url),
        reason: id,
      );
      if (!old.series.containsKey(o.parentId)) {
        expect(n.displayOrder, o.displayOrder, reason: id);
      }
    }
  });

  test('titles differ only for untitled "Part N" defaults', () {
    final diffs = <String>[];
    for (final id in old.lectures.keys) {
      final (o, n) = (old.lectures[id]!, neu.lectures[id]!);
      if (o.title == n.title) continue;
      expect(o.title, matches(RegExp(r'^Part \d+$')), reason: id);
      expect(n.title, matches(RegExp(r'^Part \d+$')), reason: id);
      diffs.add(id);
    }
    // ignore: avoid_print
    print('${diffs.length} default "Part N" titles renumbered per parent');
  });
}
