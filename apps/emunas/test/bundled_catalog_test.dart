import 'dart:convert';
import 'dart:io';

import 'package:data_models/data_models.dart';
import 'package:emunas/src/emunas_content_data_source.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_test/flutter_test.dart';

/// The whole catalog of `emunas_snapshot`. Skipped where the package has no
/// data: it is not in git (README.md, "The data").
void main() {
  final file = File.fromUri(
    _packageRoot('emunas_snapshot').resolve('data/v1/catalog.json.gzip'),
  );
  final skip = file.existsSync() ? null : 'emunas_snapshot has no data';

  test('every class is reached once, under a title of its own', () async {
    final catalog = parseCatalog(file.readAsBytesSync());
    final source = EmunasContentDataSource(catalog);
    final reached = <Lecture>[];

    Future<void> walk(String tagId) async {
      final children = await source.getChildren(
        UserTarget.navigationTag(tagId),
      );
      expect(children, isNotEmpty, reason: tagId);
      for (final child in children) {
        switch (child) {
          case LectureChild(:final lecture):
            reached.add(lecture);
          case SeriesChild(:final series):
            reached.addAll(await source.getSeriesLectures(series.id));
          case SubTagChild(:final tag):
            expect(tag.parentId, tagId);
            await walk(tag.id);
          case MetaTagChild():
            fail('No meta tags');
        }
      }
    }

    final areas = (await source.getHomeData()).areas;
    expect(areas.map((a) => a.id), ['en', 'yi']);
    for (final item in areas.expand((a) => a.topLevelItems)) {
      await walk((item.target as NavigationTagTarget).tagId);
    }

    expect(
      reached.map((l) => l.id).toList()..sort(),
      catalog.classes.map((c) => c.id).toList()..sort(),
    );
    expect(reached.where((l) => l.playableMedia == null), isEmpty);

    final byTitle = <String, List<String>>{};
    for (final l in reached) {
      (byTitle[l.title] ??= []).add(l.id);
    }
    expect(byTitle.entries.where((e) => e.value.length > 1), isEmpty);
  }, skip: skip);
}

/// Where the workspace's package config has [name]
/// (`Isolate.resolvePackageUri` is unsupported under `flutter test`).
Uri _packageRoot(String name) {
  final config = File('../../.dart_tool/package_config.json').absolute;
  final json = jsonDecode(config.readAsStringSync()) as Map<String, dynamic>;
  final package = (json['packages'] as List)
      .cast<Map<String, dynamic>>()
      .singleWhere((p) => p['name'] == name);
  return config.uri.resolve('${package['rootUri']}/');
}
