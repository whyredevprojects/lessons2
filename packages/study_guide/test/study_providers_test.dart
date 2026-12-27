import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart' hide StudyIndex;
import 'package:study_guide/study_guide.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_testing.dart';

import 'fixtures.dart';

const _key = 'chapter_09';

final _text = <TextNode>[
  TextNode(
    children: [
      TextNode(
        children: [
          for (final id in ['5ep26cuz', 'mhpqr22q', 'jgxhg273', 'exdxq6m6'])
            TextLine(id: id, text: 'שורה'),
        ],
      ),
    ],
  ),
];

ChapterAlignmentsLecture _lecture(String id, String seriesId) =>
    ChapterAlignmentsLecture(
      id: id,
      url: 'u/$id',
      title: id,
      seriesId: seriesId,
      series: 'Teacher $seriesId',
      part: '',
      durationSeconds: 2000,
      alignment: '',
    );

ChapterAlignmentsRef _ref(int lecture, double start, double end) =>
    ChapterAlignmentsRef(
      lecture: lecture,
      startSeconds: start,
      endSeconds: end,
      confidence: 1,
    );

/// Markel's two classes on chapter 9 (series 37) and another teacher's.
final _alignments = ChapterAlignments(
  chapter: _key,
  lectures: [
    _lecture(class058, '37'),
    _lecture(class059, '37'),
    _lecture('other.mp3', '5'),
  ],
  lines: [
    ChapterAlignmentsLine(
      lineId: '5ep26cuz',
      refs: [_ref(0, 7.5, 30), _ref(2, 0, 10)],
    ),
    ChapterAlignmentsLine(lineId: 'mhpqr22q', refs: [_ref(0, 30, 59)]),
    ChapterAlignmentsLine(lineId: 'jgxhg273', refs: [_ref(0, 216, 300)]),
    ChapterAlignmentsLine(lineId: 'exdxq6m6', refs: [_ref(1, 19, 80)]),
  ],
);

/// The published files: both indexes and Markel's chapter 9.
Map<String, String> _files() => {
  'study/index.json': publicIndexJson(),
  'study/index-advanced.json': advancedIndexJson(),
  'study/markel-advanced/$_key.json': chapter09Json(),
};

/// A reader over [files] (else [_files]), with the advanced series unlocked
/// unless [advanced] is false.
Future<ProviderContainer> _container({
  Map<String, String>? files,
  String? teacher,
  bool advanced = true,
  MemoryStudySource? source,
  StudyGuidePlugin Function(StudySource source) plugin = _plugin,
  bool aligned = true,
}) async {
  source ??= MemoryStudySource(files ?? _files());
  final c = await readerTestContainer(
    text: _text,
    alignments: aligned ? _alignments : null,
    plugins: [plugin(source)],
    prefs: {if (advanced) studyAdvancedUnlockedPref.key: true},
  );
  addTearDown(c.dispose);
  if (teacher != null) {
    await c.read(textSettingsProvider.notifier).setPreferredSeries(teacher);
  }
  return c;
}

StudyGuidePlugin _plugin(StudySource source) =>
    StudyGuidePlugin(source: source);

/// Keeps [provider] watched (as the pane would) and settles.
Future<void> _listen(ProviderContainer c, ProviderListenable<Object?> p) async {
  final sub = c.listen(p, (_, _) {});
  addTearDown(sub.close);
  for (var i = 0; i < 5; i++) {
    await pumpEventQueue();
  }
}

Future<void> _load(ProviderContainer c, String id, Duration at) async {
  final lecture = await c.read(contentDataSourceProvider).getLecture(id);
  await c.read(playbackProvider.notifier).load(lecture, startAt: at);
  await pumpEventQueue();
}

class _Text extends Notifier<String> {
  @override
  String build() => 'first';

  void set(String value) => state = value;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the teacher\'s guide while nothing plays; no now', () async {
    final c = await _container(teacher: '37');
    await _listen(c, studyGuideProvider(_key));
    await _listen(c, studyNowProvider(_key));
    expect(
      c.read(studyGuideChoiceProvider(_key)),
      isA<GuideShown>().having((g) => g.playing, 'playing', isNull),
    );
    final guide = c.read(studyGuideProvider(_key)).value!;
    expect(guide.chapter.blocks, hasLength(10));
    expect(c.read(studyNowProvider(_key)), isNull);
  });

  test('a class of the guide playing: its block and the block\'s progress, '
      'moving with the player', () async {
    final c = await _container();
    await _listen(c, studyNowProvider(_key));
    await _listen(c, studyBlockProgressProvider(_key));
    await _load(c, class058, const Duration(seconds: 20));
    await _listen(c, studyNowProvider(_key));
    expect(c.read(studyNowProvider(_key)), const StudyNow(block: 0));
    final player = c.read(playbackProvider.notifier) as FakeReaderPlayback;
    player.at(const Duration(milliseconds: 303560)); // halfway, the mashal
    await pumpEventQueue();
    expect(c.read(studyNowProvider(_key)), const StudyNow(block: 4));
    expect(c.read(studyBlockProgressProvider(_key)), closeTo(0.5, 0.001));
  });

  test('autoplay to the next class of the guide: the same guide, its '
      'blocks', () async {
    final c = await _container();
    await _listen(c, studyNowProvider(_key));
    await _load(c, class058, const Duration(seconds: 20));
    await _listen(c, studyGuideProvider(_key));
    final first = c.read(studyGuideProvider(_key)).value;
    await _load(c, class059, const Duration(seconds: 30));
    await _listen(c, studyNowProvider(_key));
    expect(c.read(studyNowProvider(_key)), const StudyNow(block: 8));
    // The same guide file: not read again.
    expect(identical(c.read(studyGuideProvider(_key)).value, first), isTrue);
  });

  test('another teacher\'s class: no guide', () async {
    final c = await _container(teacher: '37');
    await _listen(c, studyGuideProvider(_key));
    await _load(c, 'other.mp3', Duration.zero);
    await _listen(c, studyGuideProvider(_key));
    expect(
      c.read(studyGuideChoiceProvider(_key)),
      isA<NoGuide>().having(
        (g) => g.reason,
        'reason',
        NoGuideReason.playingHasNone,
      ),
    );
    expect(c.read(studyGuideProvider(_key)).value, isNull);
  });

  test('follow along off: no now', () async {
    final c = await _container();
    await c.read(textSettingsProvider.notifier).setFollowAlong(false);
    await _load(c, class058, const Duration(seconds: 20));
    await _listen(c, studyNowProvider(_key));
    expect(c.read(studyNowProvider(_key)), isNull);
  });

  test('the index unreachable: no guide, needs a connection', () async {
    final c = await _container(files: const {}, teacher: '37');
    await _listen(c, studyGuideChoiceProvider(_key));
    expect(
      (c.read(studyGuideChoiceProvider(_key)) as NoGuide).reason,
      NoGuideReason.unreachable,
    );
  });

  test('the guide file missing: no guide loaded', () async {
    final c = await _container(
      files: {
        'study/index.json': publicIndexJson(),
        'study/index-advanced.json': advancedIndexJson(),
      },
      teacher: '37',
    );
    await _listen(c, studyGuideProvider(_key));
    expect(c.read(studyGuideChoiceProvider(_key)), isA<GuideShown>());
    expect(c.read(studyGuideProvider(_key)).value, isNull);
  });

  group('the advanced series', () {
    test('locked: never shown, even for their class playing, and not '
        'among the guided series', () async {
      final c = await _container(teacher: '37', advanced: false);
      await _listen(c, studyGuideProvider(_key));
      expect(c.read(studyAdvancedShownProvider), isFalse);
      expect(
        (c.read(studyGuideChoiceProvider(_key)) as NoGuide).reason,
        NoGuideReason.none,
      );
      await _load(c, class058, const Duration(seconds: 20));
      await _listen(c, studyGuideProvider(_key));
      final choice = c.read(studyGuideChoiceProvider(_key)) as NoGuide;
      expect(choice.reason, NoGuideReason.playingHasNone);
      expect(choice.guided.map((s) => s.id), ['walters-original']);
      expect(c.read(studyGuideProvider(_key)).value, isNull);
    });

    test('unlocked: their class shows their guide', () async {
      final c = await _container(advanced: false);
      await _listen(c, studyGuideProvider(_key));
      await c.read(studyAdvancedUnlockedPref.provider.notifier).set(true);
      await _load(c, class058, const Duration(seconds: 20));
      await _listen(c, studyGuideProvider(_key));
      expect(
        c.read(studyGuideChoiceProvider(_key)),
        isA<GuideShown>()
            .having((g) => g.guide.series.id, 'series', 'markel-advanced')
            .having((g) => g.playing, 'playing', class058),
      );
      expect(c.read(studyGuideProvider(_key)).value, isNotNull);
    });

    test('their switch off hides them again; on or off, the indexes are '
        'read once and never pass through loading', () async {
      final source = MemoryStudySource(_files());
      final c = await _container(teacher: '37', source: source);
      final states = <AsyncValue<StudyIndex?>>[];
      final sub = c.listen(studyIndexProvider, (_, next) => states.add(next));
      addTearDown(sub.close);
      await _listen(c, studyGuideChoiceProvider(_key));
      expect(c.read(studyGuideChoiceProvider(_key)), isA<GuideShown>());
      states.clear();
      await c.read(studyAdvancedPref.provider.notifier).set(false);
      await pumpEventQueue();
      expect(
        (c.read(studyGuideChoiceProvider(_key)) as NoGuide).reason,
        NoGuideReason.none,
      );
      await c.read(studyAdvancedPref.provider.notifier).set(true);
      await pumpEventQueue();
      expect(c.read(studyGuideChoiceProvider(_key)), isA<GuideShown>());
      expect(states, isNotEmpty);
      expect(states.any((s) => s.isLoading), isFalse);
      expect(source.requests.where((r) => r.startsWith('study/index')), [
        'study/index.json',
        'study/index-advanced.json',
      ]);
    });

    test('no advanced index published: the public series alone, no '
        'error', () async {
      final c = await _container(
        teacher: '37',
        files: {
          'study/index.json': publicIndexJson(),
          'study/markel-advanced/$_key.json': chapter09Json(),
        },
      );
      await _listen(c, studyGuideChoiceProvider(_key));
      final choice = c.read(studyGuideChoiceProvider(_key)) as NoGuide;
      expect(choice.reason, NoGuideReason.none);
      expect(choice.guided.map((s) => s.id), ['walters-original']);
      expect(c.read(studyTiersProvider).value!.advancedSeries, isEmpty);
    });
  });

  group('a chapter no class is aligned to', () {
    test('no guide unless the app names a series', () async {
      final c = await _container(aligned: false);
      await _listen(c, studyGuideChoiceProvider(_key));
      expect(c.read(studyGuideChoiceProvider(_key)), isA<NoGuide>());
    });

    test("the app's series; its source may watch others", () async {
      final series = NotifierProvider<_Text, String>(_Text.new);
      final built = <String>[];
      final c = await _container(
        aligned: false,
        plugin: (source) => StudyGuidePlugin.watching((ref) {
          built.add(ref.watch(series));
          return source;
        }, defaultSeries: (ref, key) => '37'),
      );
      await _listen(c, studyGuideProvider(_key));
      expect(c.read(studyGuideProvider(_key)).value, isNotNull);
      c.read(series.notifier).set('other');
      await _listen(c, studyGuideProvider(_key));
      expect(built, ['first', 'other']);
      expect(c.read(studyGuideProvider(_key)).value, isNotNull);
    });
  });

  test('guides without a translation offer no option for one', () {
    const plugin = StudyGuidePlugin(source: _NoSource(), hasTranslation: false);
    expect(plugin.readingOptions.whereType<StudyTranslationOption>(), isEmpty);
    expect(
      const StudyGuidePlugin(source: _NoSource()).readingOptions
          .whereType<StudyTranslationOption>(),
      hasLength(1),
    );
  });

  group('preferences', () {
    test('keys under the plugin\'s id, and the shell accepts them', () {
      const plugin = StudyGuidePlugin(source: _NoSource());
      for (final p in plugin.prefs) {
        expect(p.key, startsWith('${plugin.id}.'));
      }
      expect(
        () => textShellOverrides(
          source: FakeTextSource(text: _text),
          title: (_) => 'T',
          plugins: const [plugin],
        ),
        returnsNormally,
      );
    });

    test('stored and read back through the shell\'s settings', () async {
      final c = await _container();
      expect(c.read(studyGuideViewPref.provider), isFalse);
      expect(
        c.read(studyStackRatioPref.provider),
        closeTo(defaultStackRatio, 1e-9),
      );
      await c.read(studyGuideViewPref.provider.notifier).set(true);
      await c.read(studySideRatioPref.provider.notifier).set(0.5);
      await c.read(studyAdvancedPref.provider.notifier).set(false);
      final store = c.read(textSettingsStoreProvider);
      expect(store.readValue('studyGuide.advancedUnlocked'), true);
      expect(store.readValue('studyGuide.advanced'), false);
      expect(store.readValue('studyGuide.enabled'), true);
      expect(store.readValue('studyGuide.sideRatio'), 0.5);
    });

    test('ratios clamp to the divider\'s range', () {
      expect(clampTextRatio(0.1), minTextRatio);
      expect(clampTextRatio(0.9), maxTextRatio);
      expect(clampTextRatio(0.4), 0.4);
      expect(clampTextRatio(double.nan), defaultStackRatio);
      expect(
        clampTextRatio(double.infinity, fallback: defaultSideRatio),
        defaultSideRatio,
      );
    });
  });
}

class _NoSource implements StudySource {
  const _NoSource();

  @override
  Future<StudyIndex?> index() async => null;

  @override
  Future<StudyIndex?> advancedIndex() async => null;

  @override
  Future<StudyGuide?> chapter(String file) async => null;
}
