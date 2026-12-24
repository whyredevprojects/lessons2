import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:emunas/src/emunas_content_data_source.dart';
import 'package:emunas/src/tanya_alignments.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell.dart' show chapterAlignmentsProvider;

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
    sampleClass('en3'),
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

final _timings = TanyaTimings({
  'en1': [
    _reading('a', 1, 90, confidence: 0.5),
    _reading('b', 1, 120),
    _reading('a', 1, 150),
    _reading('c', 2, 400),
  ],
  'en2': [_reading('b', 1, 20)],
  'yi1': [_reading('foreword', 0, 5), _reading('a', 1, 60)],
});

void main() {
  final alignments = TanyaAlignments(_catalog, _timings);

  test("a chapter has its area's classes only, in the catalog's order", () {
    Iterable<String>? classes(String key, String area) =>
        alignments.of(key, area: area)?.lectures.map((l) => l.id);
    expect(classes('chapter-1', 'en'), ['en1', 'en2']);
    expect(classes('chapter-2', 'en'), ['en1']);
    expect(classes('chapter-1', 'yi'), ['yi1']);
    expect(classes('foreword', 'yi'), ['yi1']);
    expect(classes('foreword', 'en'), isNull);
    expect(alignments.of('chapter-1', area: null), isNull);
  });

  test('a line plays from the reading that opens with its beginning', () {
    final data = alignments.of('chapter-1', area: 'en')!;
    final line = data.lines.singleWhere((l) => l.lineId == 'a');
    expect(line.refs.map((r) => r.startSeconds), [90, 150]);
    expect(
      data.playableRefs(line, const RefPreference(), null).first.startSeconds,
      150,
    );
  });

  test("the start of the class is offered on its first chapter only", () {
    double? offered(String key) {
      final data = alignments.of(key, area: 'en')!;
      return data.playStart(data.lines.first.refs.first).offerStartSeconds;
    }

    expect(offered('chapter-1'), 0);
    expect(offered('chapter-2'), isNull);
  });

  test('the text goes with the Tanya class playing, else the area', () async {
    final content = EmunasContentDataSource(_catalog);
    final container = ProviderContainer(
      overrides: [
        contentDataSourceProvider.overrideWithValue(content),
        userStateDataSourceProvider.overrideWithValue(
          FakeUserStateDataSource(),
        ),
        downloadServiceProvider.overrideWithValue(FakeDownloadService()),
        audioPlayerPortProvider.overrideWithValue(FakeAudioPlayerPort()),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        alignments.override,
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

    await container.read(appSettingsProvider.notifier).setArea('en');
    expect(await classes(), ['en1', 'en2']);
    await load('yi1');
    expect(await classes(), ['yi1']);
    // Not of the Tanya: the area again.
    await load('yi9');
    expect(await classes(), ['en1', 'en2']);
  });
}
