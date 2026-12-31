import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/real_data.dart';

/// The archive's seforim: their chapters, words and the classes that read them.
void main() {
  final classes = parseCatalog(realFile(catalogFile)).recordings.length;
  final books = {
    for (final book in parseLibrary(realFile(contentsFile))) book.id: book,
  };
  final chapters = <String, BookChapter>{};
  final packs = <int, Map<String, ChapterText>>{};
  ChapterText? textOf(BookChapter chapter) => packs.putIfAbsent(
    chapter.pack,
    () =>
        parseChapters(realFile(textsFile(chapter.pack)), (id) => chapters[id]!),
  )[chapter.id];

  Iterable<BookChapter> chaptersOf(List<BookNode> nodes) sync* {
    for (final node in nodes) {
      yield* node.chapters;
      yield* chaptersOf(node.nodes);
    }
  }

  for (final book in books.values) {
    for (final c in chaptersOf(book.nodes)) {
      chapters[c.id] = c;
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
