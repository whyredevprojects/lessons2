import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:app_shell/app_shell.dart';
import 'package:chassidus_archive/src/catalog_index.dart';
import 'package:chassidus_archive/src/sefarim_text.dart';
import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:text_goals/text_goals.dart' show ClassesOfChapter;
import 'package:text_shell/text_shell_plugin.dart' show cleanLineText;

import 'support/sample_archive.dart';

final classesOfChapterForTest = Provider<ClassesOfChapter>(
  (ref) => throw UnimplementedError(),
);

void main() {
  // en1 0, en2 1, yi1 2, yi2 3, he1 4: yi2 reads both chapters.
  BookChapter chapter(
    int n,
    List<int> recordings,
    List<int> opens, {
    Map<int, String> over = const {},
  }) => BookChapter(
    id: 'tanya:$n',
    name: Bilingual('Chapter $n', null),
    number: n,
    pack: 0,
    recordings: recordings,
    opens: opens,
    over: over,
  );
  final books = [
    ArchiveBook(
      id: 'tanya',
      name: const Bilingual('Tanya', 'תניא'),
      nodes: [
        BookNode(
          id: 'part',
          name: const Bilingual('Part', null),
          nodes: const [],
          chapters: [
            chapter(1, [0, 2, 3], [0, 2, 3]),
            chapter(2, [3], [], over: const {3: 'tanya:1'}),
          ],
        ),
      ],
      credits: const [
        BookCredit(edition: Bilingual('E', null), copyright: 'C', license: 'L'),
      ],
    ),
  ];
  final file = Uint8List.fromList(
    const GZipEncoder().encodeBytes(
      utf8.encode(
        jsonEncode({
          'tanya:1': {
            'lines': [
              ['aaaa', 'א'],
              ['bbbb', 'ב', 1],
            ],
            'classes': [
              [
                0,
                [
                  [5, 9, 0],
                ],
              ],
              [
                2,
                [
                  [1, 2, 1],
                ],
              ],
              [
                3,
                [
                  [60, 90, 0],
                ],
              ],
            ],
          },
          'tanya:2': {
            'lines': [
              ['cccc', '(יב) ג 1 דה'],
            ],
            'classes': [
              [
                3,
                [
                  [
                    300,
                    400,
                    0,
                    [
                      [300, 310, 5, 6],
                      [390, 400, 9, 11],
                    ],
                  ],
                ],
              ],
            ],
          },
        }),
      ),
    ),
  );
  var loads = 0;
  final source = SefarimText(CatalogIndex(sampleCatalog()), books, (_) async {
    loads++;
    return file;
  });

  test('a sefer of one part opens at its chapters', () {
    expect(source.library.books.single.chapters, hasLength(2));
    expect(source.library.fullName('tanya:1'), 'Tanya · Chapter 1');
  });

  test('which chapters a class reads is known without opening them', () {
    expect(source.chaptersOfClass, {
      'en1': ['tanya:1'],
      'yi1': ['tanya:1'],
      'yi2': ['tanya:1', 'tanya:2'],
    });
    expect(loads, 0);
  });

  test(
    'the classes on each line, a shiur\'s in the order of the text',
    () async {
      final all = (await source.chapterAlignments('tanya:1'))!;
      expect(all.lectures.map((l) => l.id), ['en1', 'yi2', 'yi1']);
      expect(all.lectures.map((l) => l.series).toSet(), {'Reb A'});
      expect(all.lines.first.lineId, 'aaaa');
      expect(all.lines.first.refs.map((r) => r.startSeconds), [5, 60]);
    },
  );

  test('the words each class reads, as the reader shows them', () async {
    final words = (await source.words('tanya:2'))['yi2']!;
    expect(words.map((w) => (w.lineId, w.start)), [
      ('cccc', 300),
      ('cccc', 390),
    ]);
    final shown = cleanLineText('(יב) ג 1 דה');
    expect(words.map((w) => shown.substring(w.from, w.to)), ['ג', 'דה']);
    expect((await source.words('tanya:1'))['en1'], isEmpty);
  });

  test('only a class\'s first chapter has its introduction', () async {
    final one = (await source.chapterAlignments('tanya:1'))!;
    final two = (await source.chapterAlignments('tanya:2'))!;
    expect(one.lectures.last.chapterStartSeconds, 0);
    expect(two.lectures.single.chapterStartSeconds, 300);
  });

  test('a class on the chapter before says from when it is here', () async {
    final parts = await source.classParts('tanya:2', englishWords);
    expect(parts.keys, ['yi2']);
    expect(parts['yi2']!.beside, isTrue);
    expect(
      parts['yi2']!.note!.replaceAll(RegExp('[\u2066-\u2069]'), ''),
      'Chapter 1, then here from 5:00',
    );
    // It opens on the first, and is on it: nothing to say there.
    expect(await source.classParts('tanya:1', englishWords), isEmpty);
  });

  test('the languages chosen, or every class when none is in them', () async {
    Future<List<String>> ids(SpokenLanguage language) async => [
      for (final l in (await source.alignments(
        'tanya:1',
        (r) => r.language == language,
        englishWords,
      ))!.lectures)
        l.id,
    ];
    expect(await ids(SpokenLanguage.yiddish), ['yi2', 'yi1']);
    expect(await ids(SpokenLanguage.hebrew), ['en1', 'yi2', 'yi1']);
  });

  test('a goal knows a chapter\'s classes without opening it', () async {
    final c = ProviderContainer(
      overrides: [
        classesOfChapterForTest.overrideWith(source.classesOfChapter),
        hiddenLanguagesProvider.overrideWithBuild((_, _) => const {'en'}),
        interfaceWordsProvider.overrideWithValue(englishWords),
      ],
    );
    addTearDown(c.dispose);
    final before = loads;
    final classes = await c.read(classesOfChapterForTest)('tanya:1');
    expect(classes.map((k) => (k.id, k.course, k.series, k.seconds)), [
      ('yi1', 's-yi', 'Reb A', 600),
      ('yi2', 's-yi', 'Reb A', 600),
    ]);
    expect(loads, before);
  });

  test('a note in the text is known once its chapter is read', () async {
    await source.chapter('tanya:1');
    expect(source.isNote('bbbb'), isTrue);
    expect(source.isNote('aaaa'), isFalse);
  });
}
