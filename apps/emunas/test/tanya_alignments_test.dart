import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:emunas/src/emunas_content_data_source.dart';
import 'package:emunas/src/emunas_library.dart';
import 'package:emunas/src/tanya_alignments.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell.dart'
    show chapterAlignmentsProvider, textSettingsProvider;

import 'support/sample_catalog.dart';

TanyaReading _reading(
  String line,
  int chapter,
  int start, {
  double confidence = 1,
}) => TanyaReading(
  lineId: line,
  chapter: chapter,
  start: Duration(seconds: start),
  end: Duration(seconds: start + 10),
  confidence: confidence,
);

final _english = sampleCatalog([
  sampleGroup('tanya-en', kind: EmunasGroupKind.series, [
    sampleClass('en1'),
    sampleClass('en2'),
    // Without timings: on a chapter others read, on one of its own, and on none.
    sampleClass('en3', perek: 'ב'),
    sampleClass('en4', perek: 'ד-ה'),
    sampleClass('en5'),
    // Without timings, on two chapters.
    sampleClass('en6', perek: 'הקדמה וב'),
    sampleClass('en7', perek: 'ב'),
  ]),
]);

final _yiddish = sampleCatalog(area: 'yi', [
  sampleGroup('tanya-yi', kind: EmunasGroupKind.series, [
    sampleClass('yi1', language: 'yi'),
  ]),
  sampleGroup('avos', [sampleClass('yi9', language: 'yi')]),
]);

final _catalog = EmunasCatalog(
  buildId: 'test',
  dataSha: null,
  languages: _english.languages,
  aiLabel: _english.aiLabel,
  areas: [..._english.areas, ..._yiddish.areas],
);

final _timings = TanyaTimings(
  {
    'en1': [
      _reading('a', 1, 90, confidence: 0.5),
      _reading('b', 1, 120),
      _reading('a', 1, 150),
      _reading('c', 2, 400),
    ],
    'en2': [_reading('b', 1, 20)],
    'yi1': [_reading('foreword', 0, 5), _reading('a', 1, 60)],
  },
  starts: {
    'en6': [
      TanyaChapterStart(chapter: 0, start: Duration(seconds: 30)),
      TanyaChapterStart(chapter: 2, start: Duration(seconds: 700)),
    ],
  },
);

void main() {
  final alignments = TanyaAlignments(_catalog, _timings);

  test('a chapter has the classes of every language, the first one leading, '
      "in the catalog's order", () {
    Iterable<String>? classes(String key, String? first) => alignments
        .of(key, first: first, words: englishWords)
        ?.lectures
        .map((l) => l.id);
    expect(classes('chapter-1', 'en'), ['en1', 'en2', 'yi1']);
    expect(classes('chapter-1', 'yi'), ['yi1', 'en1', 'en2']);
    expect(classes('chapter-1', null), ['en1', 'en2', 'yi1']);
    // Only one language has a class here, whichever is wanted.
    expect(classes('chapter-2', 'yi'), ['en1', 'en3', 'en6', 'en7']);
    expect(classes('chapter-4', null), ['en4']);
    expect(classes('chapter-5', null), isNull);
    expect(classes('foreword', 'en'), ['en6', 'yi1']);
    expect(classes('chapter-3', 'en'), isNull);
  });

  test('the languages are the series to pick from, and a line knows which '
      'of them read it', () {
    final data = alignments.of('chapter-1', first: 'yi', words: englishWords)!;
    expect(data.series.map((s) => s.id), ['tanya-yi', 'tanya-en']);
    final a = data.lines.singleWhere((l) => l.lineId == 'a');
    expect(a.refs.map((r) => data.lectures[r.lecture].id), [
      'yi1',
      'en1',
      'en1',
    ]);
    final b = data.lines.singleWhere((l) => l.lineId == 'b');
    expect(b.refs.map((r) => data.lectures[r.lecture].id), ['en1', 'en2']);
  });

  test('a class without timings reads no line, and starts at its start', () {
    final data = alignments.of('chapter-4', first: 'en', words: englishWords)!;
    expect(data.lines, isEmpty);
    expect(data.lectures.single.chapterStartSeconds, 0);
    final shared = alignments.of(
      'chapter-2',
      first: 'en',
      words: englishWords,
    )!;
    expect(
      {
        for (final l in shared.lines)
          for (final r in l.refs) shared.lectures[r.lecture].id,
      },
      {'en1'},
    );
  });

  test('a class without timings that learns two chapters starts at its place '
      'on each', () {
    for (final (key, start) in [('foreword', 30), ('chapter-2', 700)]) {
      final data = alignments.of(key, first: 'en', words: englishWords)!;
      expect(
        data.lectures.singleWhere((l) => l.id == 'en6').chapterStartSeconds,
        start,
      );
    }
  });

  test('a line plays from the reading that opens with its beginning', () {
    final data = alignments.of('chapter-1', first: 'en', words: englishWords)!;
    final line = data.lines.singleWhere((l) => l.lineId == 'a');
    // The class's own two readings, then the other language's.
    expect(line.refs.map((r) => r.startSeconds), [90, 150, 60]);
    expect(
      data.playableRefs(line, const RefPreference(), null).first.startSeconds,
      150,
    );
  });

  test("the start of the class is offered on its first chapter only", () {
    double? offered(String key) {
      final data = alignments.of(key, first: 'en', words: englishWords)!;
      return data.playStart(data.lines.first.refs.first).offerStartSeconds;
    }

    expect(offered('chapter-1'), 0);
    expect(offered('chapter-2'), isNull);
  });

  test('the text starts with the language of the Tanya class playing, else '
      'the one language shown, else the first', () async {
    final content = EmunasContentDataSource(_catalog, words: englishWords);
    final container = ProviderContainer(
      overrides: [
        contentDataSourceProvider.overrideWithValue(content),
        userStateDataSourceProvider.overrideWithValue(
          FakeUserStateDataSource(),
        ),
        downloadServiceProvider.overrideWithValue(FakeDownloadService()),
        audioPlayerPortProvider.overrideWithValue(FakeAudioPlayerPort()),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        libraryConfigProvider.overrideWithValue(emunasLibrary(_catalog)),
        ...alignments.overrides,
      ],
    );
    addTearDown(container.dispose);
    final provider = chapterAlignmentsProvider('chapter-1');
    container.listen(provider, (_, _) {});
    Future<Iterable<String>?> classes() async {
      await container.read(homeDataProvider.future);
      return (await container.read(provider.future))?.lectures.map((l) => l.id);
    }

    Future<void> load(String id) async => container
        .read(playbackProvider.notifier)
        .load(await content.getLecture(id), startPlaying: false);

    // Classes in both are shown.
    expect(await classes(), ['en1', 'en2', 'yi1']);
    container.read(hiddenLanguagesProvider.notifier).toggle('en');
    expect(await classes(), ['yi1', 'en1', 'en2']);
    await load('en1');
    expect(await classes(), ['en1', 'en2', 'yi1']);
    // Not of the Tanya: the language shown again.
    await load('yi9');
    expect(await classes(), ['yi1', 'en1', 'en2']);

    // The guide of a chapter no class reads line by line goes by the
    // language picked in the reader first.
    expect(container.read(alignments.seriesInOrder), ['tanya-yi', 'tanya-en']);
    await container
        .read(textSettingsProvider.notifier)
        .setPreferredSeries('tanya-en');
    expect(container.read(alignments.seriesInOrder), ['tanya-en', 'tanya-yi']);
  });
}
