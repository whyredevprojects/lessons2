import 'dart:io';
import 'dart:typed_data';

import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:chassidus_archive_snapshot/chassidus_archive_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/package_root.dart';

/// The bundled seforim: their chapters, words and the classes that read them.
void main() {
  final root = packageRoot('chassidus_archive_snapshot');
  Uint8List load(String asset) => File.fromUri(
    root.resolve(
      asset.replaceFirst('packages/chassidus_archive_snapshot/', ''),
    ),
  ).readAsBytesSync();

  final classes = parseCatalog(load(catalogAsset)).recordings.length;
  final books = {
    for (final book in parseLibrary(load(contentsAsset))) book.id: book,
  };
  final packs = <int, Map<String, ChapterText>>{};
  ChapterText? textOf(BookChapter chapter) => packs.putIfAbsent(
    chapter.pack,
    () => parseChapters(load(textsAsset(chapter.pack))),
  )[chapter.id];

  Iterable<BookChapter> chaptersOf(List<BookNode> nodes) sync* {
    for (final node in nodes) {
      yield* node.chapters;
      yield* chaptersOf(node.nodes);
    }
  }

  test('every chapter has its words, and its classes stay on its lines', () {
    for (final book in books.values) {
      for (final chapter in chaptersOf(book.nodes)) {
        final text = textOf(chapter);
        expect(text?.lines, isNotEmpty, reason: chapter.id);
        for (final MapEntry(key: row, value: stays) in text!.readings.entries) {
          expect(chapter.recordings, contains(row), reason: chapter.id);
          expect(row, lessThan(classes), reason: chapter.id);
          for (final stay in stays) {
            expect(
              stay.line,
              inInclusiveRange(0, text.lines.length - 1),
              reason: '${chapter.id} $row',
            );
            final line = text.lines[stay.line].text;
            expect(stay.words, isNotEmpty, reason: '${chapter.id} $row');
            for (final w in stay.words) {
              if (w.from < 0 || w.from >= w.to || w.to > line.length) {
                fail('${chapter.id} $row: ${w.from}-${w.to}');
              }
            }
          }
        }
      }
    }
  });

  test('Tehillim has its 150 chapters, with Rashi after the verses', () {
    final chapters = chaptersOf(books['tehillim']!.nodes).toList();
    expect(chapters.map((c) => c.number), [for (var n = 1; n <= 150; n++) n]);
    final text = textOf(chapters[22])!;
    expect(text.lines.first.isNote, isFalse);
    expect(text.lines.any((l) => l.isNote), isTrue);
    expect(text.readings, isNotEmpty);
  });

  test('Derech Chaim can be followed too', () {
    final chapters = chaptersOf(books['derech_chaim']!.nodes);
    expect(chapters.any((c) => textOf(c)!.readings.isNotEmpty), isTrue);
  });
}
