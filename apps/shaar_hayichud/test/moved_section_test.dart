// Favorites and recents are saved with a section's kind as well as its id. A
// section that moved from a part of its own (a tag) into another part (a
// series) must still open from what was saved.
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud/shaar_hayichud.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import 'bundled_snapshot.dart';

void main() {
  final content = ShaarHayichudContent.fromCatalog(
    parseCatalog(readBundledSnapshot('catalog.json')),
  );
  final ds = ShaarHayichudContentDataSource(content);

  test('a series opens as a tag too, with its classes in order', () async {
    final series = content.series['5']!;
    final tag = await ds.getNavigationTag(series.id);
    expect(
      (tag.id, tag.title, tag.parentId),
      (series.id, series.title, series.parentId),
    );
    final children = await ds.getChildren(UserTarget.navigationTag(tag.id));
    expect([
      for (final c in children) (c as LectureChild).lecture.id,
    ], series.lectureRefs);
  });

  test('an id that is neither is still not found', () {
    expect(
      ds.getNavigationTag('no-such-section'),
      throwsA(isA<ContentNotFoundException>()),
    );
  });
}
