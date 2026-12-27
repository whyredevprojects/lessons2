import 'dart:io';

import 'package:data_models/data_models.dart';
import 'package:emunas/src/emunas_content_data_source.dart';
import 'package:emunas/src/tanya_alignments.dart';
import 'package:emunas/src/tanya_chapters.dart';
import 'package:emunas/src/tanya_text.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:seforim_offline/seforim_offline.dart';
import 'package:text_shell/text_shell.dart'
    show chapterHasUnalignedClassProvider;
import 'package:text_shell/text_shell_plugin.dart' show chapterParagraphs;

import 'support/package_root.dart';

/// Without the invisible direction marks.
String plain(String s) => s.replaceAll(RegExp('[\u2066-\u2069]'), '');

/// The whole catalog of `emunas_snapshot`.
void main() {
  final file = File.fromUri(
    packageRoot('emunas_snapshot').resolve('data/v1/catalog.json.gzip'),
  );

  test('every class is reached once, under a title of its own', () async {
    final catalog = parseCatalog(file.readAsBytesSync());
    final source = EmunasContentDataSource(catalog, words: englishWords);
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

    final home = (await source.getHomeData()).topLevelItems;
    // The languages' folders are one; a series of each stays its own.
    final titles = [for (final i in home) plain(i.title)];
    expect(titles, containsAll(['Purim Seudos', 'Tanya · English']));
    expect(titles.toSet().length, titles.length);
    expect(titles.where((t) => t.startsWith('Parsha')), ['Parsha']);
    for (final item in home) {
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
  });

  test('every class of the Tanya series opens its chapter', () {
    final catalog = parseCatalog(file.readAsBytesSync());
    final chapters = tanyaChapters(catalog);
    final tanya = catalog.classes.where((c) => c.id.contains('-tanya-'));
    expect(tanya, isNotEmpty);
    expect(tanya.where((c) => !chapters.containsKey(c.id)), isEmpty);
  });

  test('every timed Tanya class reads lines of the chapter it opens', () async {
    final timings = parseTanyaTimings(
      File.fromUri(
        packageRoot('emunas_snapshot')
            .resolve('data/v1/tanya-timings.json.gzip'),
      ).readAsBytesSync(),
    );
    final books = packageRoot('seforim_offline').resolve('lib/books/');
    final tanya = TanyaTextSource(
      SeforimLibrary(
        (key) => File.fromUri(
          books.resolve(key.split('packages/seforim_offline/books/').last),
        ).readAsString(),
      ),
    );
    final lines = {
      for (final key in TanyaChapters.keys)
        key: {
          for (final group in chapterParagraphs(await tanya.chapter(key)))
            for (final line in group.lines) line.id,
        },
    };
    final opens = tanyaChapters(parseCatalog(file.readAsBytesSync()));

    expect(timings.classes, isNotEmpty);
    for (final MapEntry(key: id, value: readings) in timings.classes.entries) {
      final read = {for (final r in readings) TanyaChapters.keys[r.chapter]};
      expect(read, contains(opens[id]), reason: id);
      for (final r in readings) {
        expect(lines[TanyaChapters.keys[r.chapter]], contains(r.lineId));
      }
    }
  });

  test('chapters with only untimed classes are not said to have none', () {
    final catalog = parseCatalog(file.readAsBytesSync());
    final alignments = TanyaAlignments(
      catalog,
      parseTanyaTimings(
        File.fromUri(
          packageRoot('emunas_snapshot')
              .resolve('data/v1/tanya-timings.json.gzip'),
        ).readAsBytesSync(),
      ),
    );
    final container = ProviderContainer(overrides: alignments.overrides);
    addTearDown(container.dispose);
    final known = container.read(chapterHasUnalignedClassProvider);
    final untimed = [
      for (final key in TanyaChapters.keys)
        if (known(key) &&
            alignments.of(key, first: null, words: englishWords) == null)
          key,
    ];
    expect(untimed, contains(TanyaChapters.foreword));
    expect(untimed, contains(TanyaChapters.key(22)));
    expect(known(TanyaChapters.key(40)), isFalse);
  });
}
