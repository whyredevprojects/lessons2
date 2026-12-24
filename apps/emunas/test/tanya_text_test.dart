import 'dart:io';

import 'package:data_models/data_models.dart' show ContentNotFoundException;
import 'package:emunas/src/tanya_chapters.dart';
import 'package:emunas/src/tanya_text.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seforim_offline/seforim_offline.dart';
import 'package:text_shell/text_shell_plugin.dart' show chapterParagraphs;

import 'support/package_root.dart';
import 'support/sample_catalog.dart';

void main() {
  test("the first chapter of the catalog's perek opens", () {
    expect(
      {
        for (final p in [
          'א',
          'א-ב',
          'ט"ו',
          'י"ז וי"ח',
          'כ”ח',
          'כ״ג',
          'הקדמה',
          'ק',
          '',
        ])
          p: tanyaChapterKey(p),
      },
      {
        'א': 'chapter-1',
        'א-ב': 'chapter-1',
        'ט"ו': 'chapter-15',
        'י"ז וי"ח': 'chapter-17',
        'כ”ח': 'chapter-28',
        'כ״ג': 'chapter-23',
        'הקדמה': 'foreword',
        'ק': null,
        '': null,
      },
    );
  });

  test('only the classes of the Tanya series have a chapter', () {
    final catalog = sampleCatalog([
      sampleGroup('sets', [
        sampleGroup('tanya-en', kind: EmunasGroupKind.series, [
          sampleClass('t1', perek: 'ב'),
          sampleClass('t2'),
          // The catalog's perek is wrong for this one.
          sampleClass('en-tanya-en-33', perek: 'ט"ז'),
        ]),
        sampleGroup('avos', [sampleClass('a1', perek: 'ב')]),
      ]),
    ]);
    expect(tanyaChapters(catalog), {
      't1': 'chapter-2',
      'en-tanya-en-33': 'chapter-15',
    });
  });

  group('the bundled Tanya', () {
    final books = packageRoot('seforim_offline').resolve('lib/books/');
    final source = TanyaTextSource(
      SeforimLibrary(
        (key) => File.fromUri(
          books.resolve(key.split('packages/seforim_offline/books/').last),
        ).readAsString(),
      ),
    );

    test('has every chapter, each with its own lines', () async {
      final ids = <String>{};
      var lines = 0;
      for (final key in await source.chapterKeys()) {
        final chapter = chapterParagraphs(await source.chapter(key));
        expect(chapter.expand((g) => g.lines), isNotEmpty, reason: key);
        for (final line in chapter.expand((g) => g.lines)) {
          ids.add(line.id);
          lines++;
        }
      }
      expect(ids, hasLength(lines));
    });

    test('tells the notes from the text', () async {
      final lines = chapterParagraphs(await source.chapter('chapter-2'))
          .expand((g) => g.lines);
      final notes = lines.where((l) => source.isNote(l.id));
      expect(_bare(notes.single.text), startsWith('הגהה'));
    });

    test('has no other chapter', () {
      expect(
        source.chapter('chapter-54'),
        throwsA(isA<ContentNotFoundException>()),
      );
    });
  });
}

/// [text] without its vowels.
String _bare(String text) =>
    text.replaceAll(RegExp('[\u0591-\u05BD\u05BF-\u05C7]'), '');
