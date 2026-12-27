import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart' show readingSettingsProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:study_guide/study_guide.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';
import 'package:text_shell/text_shell_testing.dart';
import 'package:ui/ui.dart' show NowPlayingChip, TestKeys;

import 'fixtures.dart';

// The study guide view in the real reader (text_shell_testing's harness),
// on the trimmed chapter 9 guide of the export.

const _key = 'chapter_09';
final _guide = chapter09();

/// Chapter 9's text as the guide's passages cover it: each line's Hebrew
/// is its phrases', so phrases and lines read alike.
final _text = <TextNode>[
  TextNode(
    children: [
      for (final s in _guide.sections)
        for (final p in s.passages)
          TextNode(
            children: [
              for (final id in p.lines)
                TextLine(
                  id: id,
                  text: [
                    for (final ph in p.phraseList)
                      if (ph.lines.contains(id)) ph.he,
                  ].join(' '),
                ),
            ],
          ),
    ],
  ),
];

ChapterAlignmentsLecture _lecture(
  String id,
  String series,
  String title, {
  double? chapterStart,
}) => ChapterAlignmentsLecture(
  id: id,
  url: 'u/$id',
  title: title,
  seriesId: series,
  series: 'Teacher $series',
  part: '',
  durationSeconds: 2000,
  alignment: '',
  chapterStartSeconds: chapterStart,
);

ChapterAlignmentsRef _ref(int lecture, double start, double end) =>
    ChapterAlignmentsRef(
      lecture: lecture,
      startSeconds: start,
      endSeconds: end,
      confidence: 1,
    );

/// Markel's two classes (series 37) read the lines where the guide's
/// blocks are; another teacher's class reads the first line. Class 058's
/// part on the chapter starts at [start058] when given.
ChapterAlignments _alignmentsOf({double? start058}) => ChapterAlignments(
  chapter: _key,
  lectures: [
    _lecture(class058, '37', 'Tape 14, side 2', chapterStart: start058),
    _lecture(class059, '37', 'Tape 15, side 1'),
    _lecture('other.mp3', '5', 'Other'),
  ],
  lines: [
    ChapterAlignmentsLine(
      lineId: '5ep26cuz',
      refs: [_ref(0, 7.5, 30), _ref(2, 0, 10)],
    ),
    ChapterAlignmentsLine(lineId: 'mhpqr22q', refs: [_ref(0, 30, 59)]),
    ChapterAlignmentsLine(lineId: '7l6qoalr', refs: [_ref(0, 160, 200)]),
    ChapterAlignmentsLine(lineId: 'jgxhg273', refs: [_ref(0, 216, 300)]),
    ChapterAlignmentsLine(lineId: 'q3unnzaj', refs: [_ref(0, 1678, 1772)]),
    ChapterAlignmentsLine(lineId: 'exdxq6m6', refs: [_ref(1, 19, 80)]),
    ChapterAlignmentsLine(lineId: 'nrosmpkm', refs: [_ref(1, 80, 160)]),
  ],
);

final _alignments = _alignmentsOf();

/// The guide with class 058's first block (block 0) said from [start]
/// seconds instead of 7.5: a long talk before it the guide wasn't written
/// from.
String _firstBlockAt(double start) {
  final json = jsonDecode(chapter09Json()) as Map<String, dynamic>;
  final sections = json['sections'] as List<dynamic>;
  final passages = (sections.first as Map<String, dynamic>)['passages'];
  final blocks = (passages as List<dynamic>).first['blocks'] as List<dynamic>;
  final audio = (blocks.first as Map<String, dynamic>)['audio'] as List;
  (audio.first as Map<String, dynamic>)
    ..['start'] = start
    ..['end'] = start + 20;
  return jsonEncode(json);
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  bool on = true,
  Size size = const Size(400, 800),
  Map<String, String>? files,
  String? teacher = '37',
  (String, Duration)? playing,
  String? lineId,
  Map<String, Object> prefs = const {},
  bool advanced = true,
  Chapter? text,
  ChapterAlignments? alignments,
  FakeReaderPlayback Function() player = FakeReaderPlayback.new,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = await readerTestContainer(
    text: text ?? _text,
    alignments: alignments ?? _alignments,
    chapterKeys: const ['chapter_08', _key, 'chapter_10'],
    plugins: [
      StudyGuidePlugin(
        source: MemoryStudySource(
          files ??
              {
                'study/index.json': publicIndexJson(),
                'study/index-advanced.json': advancedIndexJson(),
                'study/markel-advanced/$_key.json': chapter09Json(),
              },
        ),
      ),
    ],
    prefs: {
      if (on) studyGuideViewPref.key: true,
      if (advanced) studyAdvancedUnlockedPref.key: true,
      ...prefs,
    },
    playing: playing,
    player: player,
  );
  addTearDown(container.dispose);
  if (teacher != null) {
    await container
        .read(textSettingsProvider.notifier)
        .setPreferredSeries(teacher);
  }
  await tester.pumpWidget(
    ReaderTestApp(container: container, chapterKey: _key, lineId: lineId),
  );
  await tester.pumpAndSettle();
  return container;
}

/// What the plugin adds to the app's Settings.
class _Settings extends ConsumerWidget {
  const _Settings();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: Column(
      children: [
        for (final row in ref.watch(readingSettingsProvider))
          ?row(context, ref),
      ],
    ),
  );
}

/// A player whose seeks land only when told ([land]), as a real one's
/// position comes later than the seek asked for.
class _SlowSeeks extends FakeReaderPlayback {
  Duration? _seek;

  @override
  Future<void> seek(Duration position) async => _seek = position;

  /// The seek asked for lands.
  void land() {
    final p = _seek;
    _seek = null;
    if (p != null) at(p);
  }
}

FakeReaderPlayback _player(ProviderContainer c) =>
    c.read(playbackProvider.notifier) as FakeReaderPlayback;

Future<void> _load(ProviderContainer c, String id, Duration at) async {
  final lecture = await c.read(contentDataSourceProvider).getLecture(id);
  await _player(c).load(lecture, startAt: at);
}

final _guideList = find.byKey(const ValueKey('study-guide-list'));

/// Where class 058 says block [block] in the guide.
double _entryStart(int block) =>
    _guide.blocks[block].audio.firstWhere((a) => a.lecture == class058).start!;
final _textView = find.byType(SingleChildScrollView);

Finder _block(int i) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.identifier == 'study-block-$i',
);

bool _selected(WidgetTester tester, int i) =>
    tester.widget<Semantics>(_block(i)).properties.selected ?? false;

/// Which blocks are marked current (built ones only).
List<int> _currentBlocks(WidgetTester tester) => [
  for (var i = 0; i < _guide.blocks.length; i++)
    if (_block(i).evaluate().isNotEmpty && _selected(tester, i)) i,
];

/// Block [i]'s top within the guide's list, or null when it isn't built.
double? _blockTop(WidgetTester tester, int i) {
  if (_block(i).evaluate().isEmpty) return null;
  return tester.getTopLeft(_block(i)).dy - tester.getTopLeft(_guideList).dy;
}

/// Whether block [i] is wholly in the guide's view (one taller than the
/// view: its top is).
bool _blockInView(WidgetTester tester, int i) {
  if (_block(i).evaluate().isEmpty) return false;
  final list = tester.getRect(_guideList);
  final r = tester.getRect(_block(i));
  if (r.top < list.top - 1 || r.top >= list.bottom) return false;
  return r.height > list.height || r.bottom <= list.bottom + 1;
}

/// Where the guide's list is: its first item in view and that item's top.
(int, double)? _guidePlace(WidgetTester tester) => _pane(tester).firstInView;

double _textOffset(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(of: _textView, matching: find.byType(Scrollable)),
    )
    .position
    .pixels;

/// Whether the nearest semantics around [f] that says is selected or not
/// says it is.
bool _selectedAround(WidgetTester tester, Finder f) => tester
    .widget<Semantics>(
      find
          .ancestor(
            of: f,
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.selected != null,
            ),
          )
          .first,
    )
    .properties
    .selected!;

StudyGuidePaneState _pane(WidgetTester tester) =>
    tester.state<StudyGuidePaneState>(find.byType(StudyGuidePane));

/// Scrolls the guide until [f] is built and in view, clear of the pinned
/// section title.
Future<void> _scrollTo(WidgetTester tester, Finder f, {double by = 200}) async {
  await tester.scrollUntilVisible(
    f,
    by,
    scrollable: find
        .descendant(of: _guideList, matching: find.byType(Scrollable))
        .first,
  );
  await tester.drag(_guideList, const Offset(0, 120));
  await tester.pumpAndSettle();
}

Future<void> _openOptions(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Reading options'));
  await tester.pumpAndSettle();
}

/// Lets the reader's timers (quiet window, marks, notes) run out.
Future<void> _drain(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpAndSettle();
}

Finder _contentsRow(String id) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.identifier == id,
);

/// The contents rows marked as where the class is.
List<String> _markedRows(WidgetTester tester) => [
  for (final w in tester.widgetList<Semantics>(
    find.byWidgetPredicate(
      (w) =>
          w is Semantics &&
          (w.properties.identifier?.startsWith('study-contents-') ?? false),
    ),
  ))
    if (w.properties.selected ?? false) w.properties.identifier!,
];

/// Opens the guide's contents: from its header when it is built, else
/// from the pinned strip.
Future<void> _openContents(WidgetTester tester) async {
  final header = find.byKey(const ValueKey('study-contents'));
  await tester.tap(
    header.evaluate().isNotEmpty
        ? header
        : find.byKey(const ValueKey('study-strip-contents')),
  );
  await tester.pumpAndSettle();
}

final _film = find.bySemanticsLabel('Mashal: The film in the projector');

/// Taps a contents row at its start: its middle may be its play button.
Future<void> _tapRow(WidgetTester tester, Finder row) => tester.tapAt(
  tester.getTopLeft(row) + Offset(24, tester.getSize(row).height / 2),
);

void main() {
  group('the reading option', () {
    test('its subtitle says what it shows, or why it can\'t', () {
      final idx = index();
      final guided = idx.series;
      final shown = GuideShown(idx.guidesOf(_key).single);
      expect(
        studyGuideAvailability(englishWords, shown),
        'Translation and explanation of the class, under the text.',
      );
      expect(
        studyGuideAvailability(englishWords, shown, wide: true),
        contains('beside'),
      );
      expect(
        studyGuideAvailability(englishWords, shown, guideLoaded: false),
        'Needs a connection the first time.',
      );
      expect(
        studyGuideAvailability(
          englishWords,
          const NoGuide(NoGuideReason.loading),
        ),
        'Checking for a study guide…',
      );
      expect(
        studyGuideAvailability(
          englishWords,
          const NoGuide(NoGuideReason.unreachable),
        ),
        'Needs a connection the first time.',
      );
      for (final reason in [NoGuideReason.none, NoGuideReason.playingHasNone]) {
        expect(
          studyGuideAvailability(
            englishWords,
            NoGuide(reason, guided: guided),
          ).replaceAll(RegExp('[\u2066-\u2069]'), ''),
          'Only for classes that have a study guide (Rabbi Benyamin Walters '
          'Original Class: chapters 1, 2, 10–32; Rabbi Markel, Advanced: '
          'chapters 1–19). Turn it on and it shows when you play one.',
        );
      }
    });

    testWidgets('in the options with its subtitle; turning it on shows the '
        'guide and is stored', (tester) async {
      final container = await _pump(tester, on: false);
      expect(find.byType(StudyGuidePane), findsNothing);
      await _openOptions(tester);
      final row = find.byKey(const ValueKey('reading-study-guide'));
      expect(row, findsOneWidget);
      expect(
        find.descendant(
          of: row,
          matching: find.text(
            'Translation and explanation of the class, under the text.',
          ),
        ),
        findsOneWidget,
      );
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(
        container
            .read(textSettingsStoreProvider)
            .readValue(studyGuideViewPref.key),
        isTrue,
      );
      expect(find.byType(StudyGuidePane), findsOneWidget);
    });

    testWidgets('"Translation" shows only with the view on; off, the guide '
        'has no phrase tables, and the place is kept', (tester) async {
      final container = await _pump(tester, on: false);
      await _openOptions(tester);
      final row = find.byKey(const ValueKey('reading-study-translation'));
      expect(row, findsNothing);
      await tester.tap(find.byKey(const ValueKey('reading-study-guide')));
      await tester.pumpAndSettle();
      expect(row, findsOneWidget);
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      expect(_pane(tester).items.items.whereType<PhrasesItem>(), isNotEmpty);
      final before = _pane(tester).firstInView!;
      final firstBefore = _pane(tester).items.items[before.$1];
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(
        container
            .read(textSettingsStoreProvider)
            .readValue(studyTranslationPref.key),
        isFalse,
      );
      expect(find.byType(PhraseTable), findsNothing);
      expect(_pane(tester).items.items.whereType<PhrasesItem>(), isEmpty);
      if (firstBefore is! PhrasesItem) {
        final after = _pane(tester).firstInView!;
        expect(
          _pane(tester).items.items[after.$1].runtimeType,
          firstBefore.runtimeType,
        );
        expect(after.$2, moreOrLessEquals(before.$2, epsilon: 0.01));
      }
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(_pane(tester).items.items.whereType<PhrasesItem>(), isNotEmpty);
    });

    testWidgets('held 20 s, it unlocks the advanced series: their switch '
        'appears, and the guide; held again, they are locked away', (
      tester,
    ) async {
      final container = await _pump(tester, advanced: false);
      final store = container.read(textSettingsStoreProvider);
      expect(find.byType(StudyGuidePane), findsNothing);
      await _openOptions(tester);
      final advanced = find.byKey(const ValueKey('reading-study-advanced'));
      final row = find.byKey(const ValueKey('reading-study-guide'));
      expect(advanced, findsNothing);

      Future<void> hold() async {
        final g = await tester.startGesture(tester.getCenter(row));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 19));
        await g.up();
        await tester.pumpAndSettle();
      }

      await hold();
      expect(advanced, findsOneWidget);
      expect(
        find.descendant(
          of: advanced,
          matching: find.text('Rabbi Markel, Advanced'),
        ),
        findsOneWidget,
      );
      expect(store.readValue(studyAdvancedUnlockedPref.key), true);
      expect(store.readValue(studyAdvancedPref.key), true);
      // The hold never toggled the view.
      expect(container.read(studyGuideViewPref.provider), isTrue);
      expect(find.byType(StudyGuidePane), findsOneWidget);

      await hold();
      expect(advanced, findsNothing);
      expect(store.readValue(studyAdvancedUnlockedPref.key), false);
      expect(store.readValue(studyAdvancedPref.key), false);
      expect(find.byType(StudyGuidePane), findsNothing);
    });

    testWidgets('the switch in Settings turns the view on, in its place', (
      tester,
    ) async {
      final container = await _pump(tester, on: false);
      expect(find.byType(StudyGuidePane), findsNothing);
      final page = tester.element(find.byType(StudyGuideBody));
      unawaited(
        Navigator.of(page)
            .push(MaterialPageRoute<void>(builder: (_) => const _Settings())),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-study-guide')));
      await tester.pumpAndSettle();
      expect(container.read(studyGuideViewPref.provider), isTrue);
      Navigator.of(page).pop();
      await tester.pumpAndSettle();
      expect(find.byType(StudyGuidePane), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Settings has no switch with no guide to show', (tester) async {
      final container = await _pump(
        tester,
        on: false,
        advanced: false,
        files: const {'study/index.json': '{"series": []}'},
      );
      Future<bool> offered() async {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: _Settings()),
          ),
        );
        await tester.pumpAndSettle();
        return find
            .byKey(const ValueKey('settings-study-guide'))
            .evaluate()
            .isNotEmpty;
      }

      expect(await offered(), isFalse);
      await container.read(studyGuideViewPref.provider.notifier).set(true);
      expect(await offered(), isTrue);
    });

    testWidgets('the advanced switch turns their guides off and on', (
      tester,
    ) async {
      final container = await _pump(tester);
      await _openOptions(tester);
      final advanced = find.byKey(const ValueKey('reading-study-advanced'));
      expect(advanced, findsOneWidget);
      await tester.tap(advanced);
      await tester.pumpAndSettle();
      expect(container.read(studyAdvancedPref.provider), isFalse);
      expect(find.byType(StudyGuidePane), findsNothing);
      // The option's subtitle now lists the guided series: a taller row.
      await tester.ensureVisible(advanced);
      await tester.pumpAndSettle();
      await tester.tap(advanced);
      await tester.pumpAndSettle();
      expect(container.read(studyAdvancedPref.provider), isTrue);
      expect(find.byType(StudyGuidePane), findsOneWidget);
    });

    testWidgets('on a chapter whose teacher has no guide: why not', (
      tester,
    ) async {
      await _pump(tester, teacher: '5');
      expect(find.byType(StudyGuidePane), findsNothing);
      await _openOptions(tester);
      expect(
        find.textContaining('Only for classes that have a study guide'),
        findsOneWidget,
      );
    });

    testWidgets('with the index unreachable: needs a connection', (
      tester,
    ) async {
      await _pump(tester, files: const {});
      await _openOptions(tester);
      expect(find.text('Needs a connection the first time.'), findsOneWidget);
    });
  });

  group('the split', () {
    testWidgets('a phone: the text above, a little over a third of the '
        'body, the guide under it', (tester) async {
      await _pump(tester);
      final text = tester.getRect(_textView);
      final guide = tester.getRect(_guideList);
      expect(text.bottom, lessThan(guide.top));
      final body = guide.bottom - text.top;
      expect(
        text.height / (body - SplitLayout.dividerExtent),
        closeTo(defaultStackRatio, 0.01),
      );
      expect(find.bySemanticsLabel('Study guide'), findsOneWidget);
      expect(find.bySemanticsLabel('Text'), findsOneWidget);
    });

    testWidgets('a wide screen: the guide on the left, the text on the '
        'right', (tester) async {
      await _pump(tester, size: const Size(1100, 800));
      final text = tester.getRect(_textView);
      final guide = tester.getRect(_guideList);
      expect(guide.right, lessThan(text.left));
      expect(
        text.width / (1100 - SplitLayout.dividerExtent),
        closeTo(0.42, 0.01),
      );
      // The phrases are a table of two columns there.
      // (Its Hebrew is also the text's line: the guide's row.)
      final he = tester.getRect(
        find.descendant(
          of: _guideList,
          matching: find.text(_guide.sections[0].passages[0].phraseList[1].he),
        ),
      );
      final en = tester.getRect(
        find.descendant(
          of: _guideList,
          matching: find.textContaining(
            'So how could it be?',
            findRichText: true,
          ),
        ),
      );
      expect(en.right, lessThan(he.left));
    });

    testWidgets('no guide for the chapter: the plain reader', (tester) async {
      await _pump(tester, teacher: '5');
      expect(_guideList, findsNothing);
      expect(_textView, findsOneWidget);
    });

    testWidgets('a class with no guide takes over: the plain text, with a '
        'note once for that class', (tester) async {
      final container = await _pump(tester, playing: (class058, Duration.zero));
      expect(find.byType(StudyGuidePane), findsOneWidget);
      await _load(container, 'other.mp3', Duration.zero);
      await tester.pumpAndSettle();
      expect(find.byType(StudyGuidePane), findsNothing);
      expect(find.text(englishWords.noGuideForClass), findsOneWidget);
      await _drain(tester);
      await _load(container, class058, Duration.zero);
      await tester.pumpAndSettle();
      expect(find.byType(StudyGuidePane), findsOneWidget);
      await _load(container, 'other.mp3', Duration.zero);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(englishWords.noGuideForClass), findsNothing);
      await _drain(tester);
    });

    testWidgets('turning the view on keeps the text\'s scroll offset', (
      tester,
    ) async {
      final container = await _pump(tester, on: false);
      await tester.drag(_textView, const Offset(0, -200));
      await tester.pumpAndSettle();
      final before = _textOffset(tester);
      expect(before, greaterThan(0));
      await container.read(studyGuideViewPref.provider.notifier).set(true);
      await tester.pumpAndSettle();
      expect(find.byType(StudyGuidePane), findsOneWidget);
      expect(_textOffset(tester), closeTo(before, 1));
      await _drain(tester);
    });

    testWidgets('the divider: dragged, reset by a double tap, stepped as a '
        'slider; the share stored', (tester) async {
      final container = await _pump(tester);
      final divider = find.byKey(const ValueKey('study-divider'));
      double textHeight() => tester.getSize(_textView).height;
      final before = textHeight();
      await tester.drag(divider, const Offset(0, 120));
      await tester.pumpAndSettle();
      // Less the drag's touch slop.
      expect(textHeight(), closeTo(before + 100, 4));
      final stored =
          container
                  .read(textSettingsStoreProvider)
                  .readValue(studyStackRatioPref.key)
              as double;
      expect(stored, greaterThan(defaultStackRatio));
      // Past the bounds, it stops at 70%.
      await tester.drag(divider, const Offset(0, 800));
      await tester.pumpAndSettle();
      expect(container.read(studyStackRatioPref.provider), maxTextRatio);

      await tester.tap(divider);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(divider);
      await tester.pumpAndSettle();
      expect(container.read(studyStackRatioPref.provider), defaultStackRatio);
      expect(textHeight(), closeTo(before, 2));

      final slider = tester.widget<Semantics>(divider).properties;
      expect(slider.slider, isTrue);
      expect(slider.value, 'Text 38%');
      expect(slider.increasedValue, 'Text 43%');
      slider.onIncrease!();
      await tester.pumpAndSettle();
      expect(
        container.read(studyStackRatioPref.provider),
        closeTo(defaultStackRatio + 0.05, 1e-9),
      );
      await _drain(tester);
    });
  });

  group('following the class', () {
    testWidgets('the block the class is on is selected, and moves on with '
        'it; its rail fills', (tester) async {
      final container = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 10)),
      );
      expect(_currentBlocks(tester), [0]);
      final rail = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is RailPainter,
      );
      double filled() =>
          (tester.widget<CustomPaint>(rail).painter! as RailPainter).filled;
      final early = filled();
      _player(container).at(const Duration(seconds: 50));
      await tester.pumpAndSettle();
      expect(filled(), greaterThan(early));
      _player(container).at(const Duration(seconds: 170));
      await tester.pumpAndSettle();
      expect(_currentBlocks(tester), [1]);
      // Its top 15% down the pane, under its 14 px gap.
      expect(
        _blockTop(tester, 1),
        closeTo(tester.getSize(_guideList).height * 0.15 + 14, 2),
      );
    });

    testWidgets('follow brings a far block to 15% down the pane', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 10)),
      );
      _player(container).at(const Duration(seconds: 1700));
      await tester.pumpAndSettle();
      expect(_currentBlocks(tester), [5]);
      final height = tester.getSize(_guideList).height;
      // The item's top; the block sits under its 14 px gap.
      expect(_blockTop(tester, 5), closeTo(height * 0.15 + 14, 2));
    });

    testWidgets('a scroll by hand pauses following: the chip shows, a new '
        'block doesn\'t scroll; the chip brings it back', (tester) async {
      final container = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 10)),
      );
      await tester.drag(_guideList, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(_pane(tester).isFollowPaused, isTrue);
      final chip = find.byKey(TestKeys.nowPlayingChip);
      expect(chip, findsOneWidget);
      expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
      final offset = _guidePlace(tester);
      _player(container).at(const Duration(seconds: 1700));
      await tester.pumpAndSettle();
      expect(_guidePlace(tester), offset);
      // Block 5 is further down.
      expect(find.byIcon(Icons.arrow_downward), findsOneWidget);

      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(chip, findsNothing);
      expect(_blockInView(tester, 5), isTrue);
    });

    testWidgets('a play resumes following', (tester) async {
      final container = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 10)),
      );
      await tester.drag(_guideList, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(_pane(tester).isFollowPaused, isTrue);
      // A line played from the text.
      await tester.tap(find.byType(LinePlayButton).first);
      await tester.pumpAndSettle();
      expect(_pane(tester).isFollowPaused, isFalse);
      expect(container.read(playbackProvider).position.inSeconds, 7);
      expect(_blockInView(tester, 0), isTrue);
      await _drain(tester);
    });

    testWidgets('scrolling the block back into view resumes following', (
      tester,
    ) async {
      await _pump(tester, playing: (class058, const Duration(seconds: 10)));
      await tester.drag(_guideList, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(_pane(tester).isFollowPaused, isTrue);
      await tester.drag(_guideList, const Offset(0, 600));
      await tester.pumpAndSettle();
      expect(_pane(tester).isFollowPaused, isFalse);
    });

    testWidgets('a folded section stays folded; its title is current', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 10)),
      );
      final title = find.text(_guide.sections[1].title);
      await _scrollTo(tester, title);
      await tester.tap(title);
      await tester.pumpAndSettle();
      expect(
        find.text('The film in the projector', findRichText: true),
        findsNothing,
      );
      _player(container).at(const Duration(seconds: 300));
      await tester.pumpAndSettle();
      expect(_currentBlocks(tester), isEmpty);
      expect(find.textContaining('MASHAL'), findsNothing);
      expect(
        _selectedAround(tester, find.text(_guide.sections[1].title)),
        isTrue,
      );
    });

    testWidgets('with follow along off: nothing selected, no scrolling', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 10)),
      );
      await container.read(textSettingsProvider.notifier).setFollowAlong(false);
      await tester.pumpAndSettle();
      expect(_currentBlocks(tester), isEmpty);
      final offset = _guidePlace(tester);
      _player(container).at(const Duration(seconds: 1700));
      await tester.pumpAndSettle();
      expect(_guidePlace(tester), offset);
      expect(_currentBlocks(tester), isEmpty);
    });

    testWidgets('opened at a line: the guide starts at its passage', (
      tester,
    ) async {
      await _pump(tester, lineId: 'exdxq6m6');
      final pane = _pane(tester);
      final header = pane.items.itemOfLine('exdxq6m6')!;
      expect(pane.items.items[header], isA<PassageHeaderItem>());
      expect(pane.topOf(header), closeTo(0.15, 0.01));
      await _drain(tester);
    });
  });

  group('acting from the guide', () {
    testWidgets('a block\'s play button plays the class from the block', (
      tester,
    ) async {
      final container = await _pump(tester);
      final button = find.bySemanticsLabel('Play from 2:40');
      await _scrollTo(tester, button);
      expect(button, findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();
      final state = container.read(playbackProvider);
      expect(state.currentLecture?.id, class058);
      expect(state.position, const Duration(milliseconds: 160500));
      expect(_currentBlocks(tester), [1]);
      await _drain(tester);
    });

    testWidgets('a class\'s first block, a short way into its part on the '
        'chapter: played from the part\'s start, as the text\'s first line', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        alignments: _alignmentsOf(start058: 0),
      );
      expect(find.textContaining('Start of class'), findsNothing);
      final button = find.bySemanticsLabel('Play from 0:07');
      await _scrollTo(tester, button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      final state = container.read(playbackProvider);
      expect(state.currentLecture?.id, class058);
      expect(state.position, Duration.zero);
      expect(container.read(fromStartOfferProvider), isNull);
      // Once under way (at zero the guide waits for the seek), the intro
      // holds the first block.
      _player(container).at(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(_currentBlocks(tester), [0]);
      await _drain(tester);
    });

    testWidgets('a class\'s first block long after its part starts: a '
        '"Start of class" row above it; its play button plays the block and '
        'offers the start, as the text\'s first line does', (tester) async {
      final container = await _pump(
        tester,
        alignments: _alignmentsOf(start058: 0),
        files: {
          'study/index.json': publicIndexJson(),
          'study/index-advanced.json': advancedIndexJson(),
          'study/markel-advanced/$_key.json': _firstBlockAt(75),
        },
      );
      final row = find.text('Start of class · 1:15 before this block');
      await _scrollTo(tester, row);
      expect(row, findsOneWidget);
      // Above class 058's first block, the only one with a long lead-in.
      expect(
        tester.getBottomLeft(row).dy,
        lessThanOrEqualTo(tester.getTopLeft(_block(0)).dy),
      );
      expect(find.textContaining('Start of class'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Play from 1:15'));
      await tester.pumpAndSettle();
      expect(
        container.read(playbackProvider).position,
        const Duration(seconds: 75),
      );
      // Until 058's next line in the text (160 s).
      expect(
        container.read(fromStartOfferProvider),
        const StartOffer(
          lectureId: class058,
          start: Duration.zero,
          lineStart: Duration(seconds: 75),
          until: Duration(seconds: 160),
        ),
      );
      // A later block plays from itself, the offer gone.
      final later = find.bySemanticsLabel('Play from 2:40');
      await _scrollTo(tester, later);
      await tester.tap(later);
      await tester.pumpAndSettle();
      expect(
        container.read(playbackProvider).position,
        const Duration(milliseconds: 160500),
      );
      expect(container.read(fromStartOfferProvider), isNull);

      // The row plays the class from its start.
      await _scrollTo(tester, row, by: -200);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(container.read(playbackProvider).position, Duration.zero);
      expect(container.read(fromStartOfferProvider), isNull);
      await _drain(tester);
    });

    testWidgets('another class\'s block: a hollow button that names it', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 10)),
      );
      final button = find.bySemanticsLabel('Play class 059 from 0:19');
      await _scrollTo(tester, button, by: 400);
      expect(button, findsOneWidget);
      expect(
        find.descendant(
          of: _block(8),
          matching: find.byIcon(Icons.play_arrow_outlined),
        ),
        findsOneWidget,
      );
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(container.read(playbackProvider).currentLecture?.id, class059);
      expect(_currentBlocks(tester), [8]);
      await _drain(tester);
    });

    testWidgets('playing a block of a class not yet loaded: the guide waits '
        'for the seek, never showing that class\'s first block', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 170)),
      );
      expect(_currentBlocks(tester), [1]);
      final place = _guidePlace(tester);
      // app_core's load: the class is 059 at once, at zero (its intro,
      // block 7), loading until the seek to the block lands.
      await _load(container, class059, Duration.zero);
      _player(container).loading(true);
      await tester.pumpAndSettle();
      expect(_currentBlocks(tester), [1]);
      expect(_guidePlace(tester), place);
      // Loaded, still at zero while the seek is on its way: still held.
      _player(container).loading(false);
      await tester.pumpAndSettle();
      expect(_currentBlocks(tester), [1]);
      expect(_guidePlace(tester), place);
      // The seek lands on the block asked for.
      _player(container).at(const Duration(seconds: 85));
      await tester.pumpAndSettle();
      expect(_currentBlocks(tester), [9]);
      // Buffering mid-class holds the block too.
      _player(container).loading(true);
      _player(container).at(Duration.zero);
      await tester.pumpAndSettle();
      expect(_currentBlocks(tester), [9]);
      _player(container).loading(false);
      _player(container).at(const Duration(seconds: 90));
      await tester.pumpAndSettle();
      expect(_currentBlocks(tester), [9]);
      await _drain(tester);
    });

    testWidgets('a line tapped in the text: its passage is shown, following '
        'paused, nothing played; a line being read brings following back', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 10)),
      );
      final pane = _pane(tester);
      final before = container.read(playbackProvider).position;
      // Far from the block the class is on.
      final far = _guide.sections.last.passages.last.lines.first;
      final textLine = find.byWidgetPredicate(
        (w) => w is ReaderLineView && w.line.id == far,
      );
      await tester.ensureVisible(textLine);
      await tester.pumpAndSettle();
      await tester.tap(textLine);
      await tester.pumpAndSettle();
      final header = pane.items.itemOfLine(far)!;
      expect(pane.topOf(header), closeTo(0.15, 0.01));
      expect(pane.isFollowPaused, isTrue);
      expect(container.read(playbackProvider).position, before);

      final reading = find.byWidgetPredicate(
        (w) => w is ReaderLineView && w.current.value.contains(w.line.id),
      );
      await tester.ensureVisible(reading.first);
      await tester.pumpAndSettle();
      await tester.tap(reading.first);
      await tester.pumpAndSettle();
      expect(pane.isFollowPaused, isFalse);
      expect(_blockInView(tester, 0), isTrue);
      await _drain(tester);
    });

    testWidgets('a phrase shows its line in the text', (tester) async {
      await _pump(tester);
      final line = _guide.sections[1].passages[0].phraseList[0];
      final phrase = find.text(line.he);
      await _scrollTo(tester, phrase);
      final textLine = find.byWidgetPredicate(
        (w) => w is ReaderLineView && w.line.id == 'jgxhg273',
      );
      final view = tester.getRect(_textView);
      expect(tester.getRect(textLine).top, greaterThan(view.bottom));
      await tester.tap(phrase.first);
      await tester.pumpAndSettle();
      expect(tester.getRect(textLine).top, lessThan(view.bottom));
      expect(tester.widget<ReaderLineView>(textLine).marked.value, 'jgxhg273');
      await _drain(tester);
    });

    testWidgets('a phrase\'s play button: the class from where he gives its '
        'English; the phrase stays in view through its block, highlighted '
        'with a replay button, and its line is followed in the text', (
      tester,
    ) async {
      final container = await _pump(tester);
      final phrase = _guide.sections[0].passages[1].phraseList[1];
      expect(phrase.audio?.start, 169.3);
      final button = find.bySemanticsLabel('Play from 2:49');
      await _scrollTo(tester, button);
      expect(button, findsOneWidget);
      // A phrase he only reads has none.
      final readOnly = _guide.sections[0].passages[1].phraseList[0];
      expect(readOnly.audio, isNull);
      await tester.tap(button);
      await tester.pumpAndSettle();
      final state = container.read(playbackProvider);
      expect(state.currentLecture?.id, class058);
      expect(state.position, const Duration(milliseconds: 169300));
      // Its block is current, but the guide stays on the phrase.
      expect(container.read(studyNowProvider(_key))?.block, 1);
      final row = find.ancestor(
        of: find.text(phrase.he),
        matching: find.byKey(const ValueKey('study-phrase-1')),
      );
      final list = tester.getRect(_guideList);
      final r = tester.getRect(row);
      expect(r.top, greaterThanOrEqualTo(list.top));
      expect(r.bottom, lessThanOrEqualTo(list.bottom));
      expect(_selectedAround(tester, find.text(phrase.he).first), isTrue);
      expect(
        find.descendant(of: row, matching: find.byIcon(Icons.replay)),
        findsOneWidget,
      );
      // The text follows the class to the phrase's line.
      final textLine = find.byWidgetPredicate(
        (w) => w is ReaderLineView && w.line.id == '7l6qoalr',
      );
      final view = tester.getRect(_textView);
      expect(tester.getRect(textLine).top, lessThan(view.bottom));
      expect(tester.getRect(textLine).bottom, greaterThan(view.top));
      // Once he has said it, the guide stays on it through its block (a
      // play from the guide holds on what was played)…
      final at = tester.getTopLeft(row).dy;
      _player(container).at(const Duration(seconds: 178));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(row).dy, closeTo(at, 1));
      expect(_pane(tester).hasFocus, isTrue);
      // …and following goes on with the next block.
      _player(container).at(const Duration(seconds: 198));
      await tester.pumpAndSettle();
      expect(_pane(tester).hasFocus, isFalse);
      expect(_currentBlocks(tester), [2]);
      expect(_block(2), findsOneWidget);
      await _drain(tester);
    });

    testWidgets('the phrases of the line being read are highlighted', (
      tester,
    ) async {
      // 7l6qoalr, read from 160s, is two phrases: the first he reads
      // without translating (the Hebrew alone), the second he translates.
      final container = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 170)),
      );
      final phrases = _guide.sections[0].passages[1].phraseList;
      expect(phrases[0].en, isNull);
      expect(phrases[1].en, isNotNull);
      bool selected(int i) => _selectedAround(tester, find.text(phrases[i].he));
      expect(container.read(playbackProvider).currentLecture?.id, class058);
      expect(selected(0), isTrue);
      expect(selected(1), isTrue);
      expect(selected(2), isFalse);
      // The passage before it: not the line being read.
      final before = _guide.sections[0].passages[0].phraseList;
      expect(_selectedAround(tester, find.text(before[1].he)), isFalse);
    });
  });
  group('the contents', () {
    testWidgets('a phone: the header\'s "Contents" opens a bottom sheet '
        'of the sections and their meshalim', (tester) async {
      await _pump(tester);
      await tester.tap(find.byKey(const ValueKey('study-contents')));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(_film, findsOneWidget);
      expect(find.text('Class 1 · 4:28'), findsOneWidget);
      expect(_markedRows(tester), isEmpty);
    });

    testWidgets('the pinned strip opens them; its own button folds the '
        'section', (tester) async {
      await _pump(tester);
      await tester.drag(_guideList, const Offset(0, -500));
      await tester.pumpAndSettle();
      final strip = find.byKey(const ValueKey('study-strip-contents'));
      expect(strip, findsOneWidget);
      await tester.tap(strip);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      // The sheet closes by its barrier.
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      final section = tester.widget<SectionStrip>(find.byType(SectionStrip));
      await tester.tap(find.byTooltip('Fold section'));
      await tester.pumpAndSettle();
      final s = _guide.sections.indexWhere((x) => x.title == section.title);
      expect(
        _pane(tester).items.items
            .whereType<SectionTitleItem>()
            .elementAt(s)
            .collapsed,
        isTrue,
      );
    });

    testWidgets('with a block current: its row is marked and in view', (
      tester,
    ) async {
      await _pump(tester, playing: (class058, const Duration(seconds: 300)));
      expect(_currentBlocks(tester), [4]);
      await _openContents(tester);
      expect(_markedRows(tester), ['study-contents-block-4']);
      final sheet = tester.getRect(find.byType(BottomSheet));
      final row = tester.getRect(_contentsRow('study-contents-block-4'));
      expect(row.top, greaterThanOrEqualTo(sheet.top));
      expect(row.bottom, lessThanOrEqualTo(sheet.bottom));
      await _drain(tester);
    });

    testWidgets('a row tapped: the sheet closes and the block is shown, '
        'following paused; the row the class is on brings it back', (
      tester,
    ) async {
      await _pump(tester, playing: (class058, const Duration(seconds: 10)));
      expect(_currentBlocks(tester), [0]);
      await _openContents(tester);
      await _tapRow(tester, _film);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      final pane = _pane(tester);
      expect(pane.topOf(pane.items.itemOfBlock(4)!), closeTo(0.15, 0.01));
      expect(pane.isFollowPaused, isTrue);
      final chip = find.byKey(TestKeys.nowPlayingChip);
      expect(chip, findsOneWidget);

      await _openContents(tester);
      expect(_markedRows(tester), ['study-contents-section-0']);
      await _tapRow(tester, _contentsRow('study-contents-section-0'));
      await tester.pumpAndSettle();
      expect(pane.isFollowPaused, isFalse);
      expect(chip, findsNothing);
      expect(_blockInView(tester, 0), isTrue);
      await _drain(tester);
    });

    testWidgets('a section\'s row shows its title at the top', (tester) async {
      await _pump(tester);
      await _openContents(tester);
      await _tapRow(tester, _contentsRow('study-contents-section-2'));
      await tester.pumpAndSettle();
      final pane = _pane(tester);
      final title = pane.items.items.indexWhere(
        (i) => i is SectionTitleItem && i.section == 2,
      );
      expect(pane.topOf(title), closeTo(0, 0.01));
      // Nothing plays: following isn't paused.
      expect(pane.isFollowPaused, isFalse);
    });

    testWidgets('a jump into a folded section unfolds it', (tester) async {
      await _pump(tester);
      final title = find.text(_guide.sections[1].title);
      await _scrollTo(tester, title);
      await tester.tap(title);
      await tester.pumpAndSettle();
      expect(_block(4), findsNothing);
      await _openContents(tester);
      await _tapRow(tester, _film);
      await tester.pumpAndSettle();
      expect(_blockInView(tester, 4), isTrue);
      expect(
        _pane(tester).items.items
            .whereType<SectionTitleItem>()
            .elementAt(1)
            .collapsed,
        isFalse,
      );
    });

    testWidgets('a row\'s play button plays the class from there, unfolding '
        'its section; following lands on it', (tester) async {
      final container = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 10)),
      );
      final title = find.text(_guide.sections[1].title);
      await _scrollTo(tester, title);
      await tester.tap(title);
      await tester.pumpAndSettle();
      expect(_pane(tester).isFollowPaused, isTrue);
      await _openContents(tester);
      await tester.tap(
        find.bySemanticsLabel('Play this mashal, class 1, from 4:28'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      final state = container.read(playbackProvider);
      expect(state.currentLecture?.id, class058);
      expect(state.position, const Duration(milliseconds: 268800));
      expect(_pane(tester).isFollowPaused, isFalse);
      expect(_currentBlocks(tester), [4]);
      expect(_blockInView(tester, 4), isTrue);
      await _drain(tester);
    });

    testWidgets('with follow along off: no row marked', (tester) async {
      final container = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 300)),
      );
      await container.read(textSettingsProvider.notifier).setFollowAlong(false);
      await tester.pumpAndSettle();
      await _openContents(tester);
      expect(_film, findsOneWidget);
      expect(_markedRows(tester), isEmpty);
    });

    testWidgets('a wide screen: a popover, closed by Esc', (tester) async {
      await _pump(tester, size: const Size(1100, 800));
      await _openContents(tester);
      expect(find.byType(BottomSheet), findsNothing);
      expect(_film, findsOneWidget);
      expect(find.byTooltip('Close'), findsOneWidget);
      // Within the guide's pane, on the left.
      final list = tester.getRect(_guideList);
      final row = tester.getRect(_film);
      expect(row.left, greaterThanOrEqualTo(list.left));
      expect(row.right, lessThanOrEqualTo(list.right));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_film, findsNothing);
      // A row tapped closes it too, and shows the block.
      await _openContents(tester);
      await _tapRow(tester, _film);
      await tester.pumpAndSettle();
      expect(_film, findsNothing);
      expect(_blockInView(tester, 4), isTrue);
    });
  });

  group('keeping text and guide together', () {
    const linked = {'studyGuide.scrollTogether': true};

    ReaderScope scope(WidgetTester tester) =>
        tester.widget<StudyGuideBody>(find.byType(StudyGuideBody)).scope;

    Finder textLine(String id) =>
        find.byWidgetPredicate((w) => w is ReaderLineView && w.line.id == id);

    /// Line [id]'s top as a share of the text's pane.
    double textTop(WidgetTester tester, String id) {
      final view = tester.getRect(_textView);
      return (tester.getRect(textLine(id)).top - view.top) / view.height;
    }

    /// Whether line [id] shows in the text's pane.
    bool inText(WidgetTester tester, String id) =>
        tester.getRect(textLine(id)).overlaps(tester.getRect(_textView));

    /// Lets a pane at rest move the other (the idle wait, then the move).
    Future<void> settle(WidgetTester tester) async {
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
    }

    /// The guide's item for the text's anchor line now.
    int textAnchorItem(WidgetTester tester) {
      final view = scope(tester).view.value;
      return _pane(tester).items.itemOfTextLine(view.anchorLine!, view.order)!;
    }

    /// The first line (in the text) of the passage at the guide's anchor.
    String guideAnchorLine(WidgetTester tester) {
      final pane = _pane(tester);
      final order = scope(tester).view.value.order;
      return pane.items.linesOf(pane.anchorItem!).firstWhere(order.contains);
    }

    testWidgets('the preference is off by default: a drag moves only its '
        'own pane', (tester) async {
      final container = await _pump(tester);
      expect(container.read(studyScrollTogetherPref.provider), isFalse);
      final guide = _guidePlace(tester);
      await tester.drag(_textView, const Offset(0, -400));
      await settle(tester);
      expect(_guidePlace(tester), guide);
      final text = _textOffset(tester);
      await tester.drag(_guideList, const Offset(0, -5000));
      await settle(tester);
      expect(_textOffset(tester), text);
      await _drain(tester);
    });

    testWidgets('"Keep text and guide together" in the options, after '
        '"Translation", only with the view on', (tester) async {
      final container = await _pump(tester, on: false);
      await _openOptions(tester);
      final row = find.byKey(const ValueKey('reading-study-together'));
      expect(row, findsNothing);
      await tester.tap(find.byKey(const ValueKey('reading-study-guide')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(row).dy,
        greaterThan(
          tester
              .getTopLeft(
                find.byKey(const ValueKey('reading-study-translation')),
              )
              .dy,
        ),
      );
      expect(
        find.descendant(
          of: row,
          matching: find.text(
            'Scrolling one brings the other to the same passage.',
          ),
        ),
        findsOneWidget,
      );
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(container.read(studyScrollTogetherPref.provider), isTrue);
      expect(
        container
            .read(textSettingsStoreProvider)
            .readValue(studyScrollTogetherPref.key),
        isTrue,
      );
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(container.read(studyScrollTogetherPref.provider), isFalse);
    });

    testWidgets('the divider\'s chain link flips it, in both splits, and '
        'says whether it is on', (tester) async {
      for (final size in const [Size(400, 800), Size(1100, 800)]) {
        final container = await _pump(tester, size: size);
        final link = find.byKey(const ValueKey('study-link'));
        expect(link, findsOneWidget);
        expect(find.byIcon(Icons.link_off), findsOneWidget);
        Semantics semantics() => tester.widget<Semantics>(link);
        expect(semantics().properties.toggled, isFalse);
        expect(semantics().properties.label, 'Keep text and guide together');
        expect(
          find.byWidgetPredicate(
            (w) => w is Tooltip && w.message == 'Keep text and guide together',
          ),
          findsOneWidget,
        );
        await tester.tap(link);
        await tester.pumpAndSettle();
        expect(container.read(studyScrollTogetherPref.provider), isTrue);
        expect(semantics().properties.toggled, isTrue);
        expect(find.byIcon(Icons.link), findsOneWidget);
        await tester.tap(link);
        await tester.pumpAndSettle();
        expect(container.read(studyScrollTogetherPref.provider), isFalse);
      }
      // The divider still drags from its middle, beside the link.
      await _pump(tester);
      final divider = find.byKey(const ValueKey('study-divider'));
      final before = tester.getSize(_textView).height;
      await tester.drag(divider, const Offset(0, 60));
      await tester.pumpAndSettle();
      expect(tester.getSize(_textView).height, greaterThan(before + 20));
    });

    testWidgets('the guide alone: no link, and no syncing', (tester) async {
      await _pump(tester, size: const Size(500, 280), prefs: linked);
      expect(find.byType(StudyGuidePane), findsOneWidget);
      expect(find.byKey(const ValueKey('study-link')), findsNothing);
      final text = tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byType(SingleChildScrollView, skipOffstage: false),
              matching: find.byType(Scrollable, skipOffstage: false),
            ),
          )
          .position;
      expect(text.pixels, 0);
      await tester.drag(_guideList, const Offset(0, -600));
      await settle(tester);
      expect(text.pixels, 0);
    });

    testWidgets('a text drag brings the guide\'s passage 15% down', (
      tester,
    ) async {
      await _pump(tester, prefs: linked);
      await tester.drag(_textView, const Offset(0, -500));
      await settle(tester);
      final item = textAnchorItem(tester);
      expect(_pane(tester).items.items[item], isA<PassageHeaderItem>());
      expect(_pane(tester).topOf(item), closeTo(0.15, 0.01));
      // Not playing: nothing to pause.
      expect(_pane(tester).isFollowPaused, isFalse);
      await _drain(tester);
    });

    testWidgets('a text line no passage has goes with the passage before it', (
      tester,
    ) async {
      // Six lines of the book's that the guide doesn't cover, after
      // section 1's first passage.
      final after = _guide.sections[1].passages[0].lines.last;
      final gaps = [for (var i = 0; i < 6; i++) 'gap$i'];
      final text = <TextNode>[
        TextNode(
          children: [
            for (final s in _guide.sections)
              for (final p in s.passages)
                TextNode(
                  children: [
                    for (final id in p.lines)
                      TextLine(
                        id: id,
                        text: [
                          for (final ph in p.phraseList)
                            if (ph.lines.contains(id)) ph.he,
                        ].join(' '),
                      ),
                    if (p.lines.contains(after))
                      for (final id in gaps)
                        TextLine(id: id, text: 'שורה בלי ביאור'),
                  ],
                ),
          ],
        ),
      ];
      await _pump(tester, prefs: linked, text: text);
      scope(tester).alignLine('gap3', alignment: 0.25, animate: false);
      await tester.pumpAndSettle();
      // A short drag by hand: the anchor stays among the gap lines.
      await tester.drag(_textView, const Offset(0, -30));
      await settle(tester);
      expect(scope(tester).view.value.anchorLine, startsWith('gap'));
      final pane = _pane(tester);
      final header = pane.items.itemOfLine(after)!;
      expect(pane.items.items[header], isA<PassageHeaderItem>());
      expect(pane.topOf(header), closeTo(0.15, 0.01));
      await _drain(tester);
    });

    testWidgets('a guide drag brings the text\'s line a quarter down, and '
        'nothing echoes back', (tester) async {
      await _pump(tester, prefs: linked);
      await tester.drag(_guideList, const Offset(0, -5000));
      await settle(tester);
      final line = guideAnchorLine(tester);
      expect(_textOffset(tester), greaterThan(0));
      expect(textTop(tester, line), closeTo(0.25, 0.01));
      final guide = _guidePlace(tester);
      final text = _textOffset(tester);
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      expect(_guidePlace(tester), guide);
      expect(_textOffset(tester), text);
      await _drain(tester);
    });

    testWidgets('a long guide fling lands the text right', (tester) async {
      await _pump(tester, prefs: linked);
      await tester.fling(_guideList, const Offset(0, -1200), 4000);
      await settle(tester);
      expect(_textOffset(tester), greaterThan(0));
      final line = guideAnchorLine(tester);
      expect(textTop(tester, line), closeTo(0.25, 0.01));
      await _drain(tester);
    });

    testWidgets('nothing moves when the other pane shows the passage already', (
      tester,
    ) async {
      await _pump(tester, prefs: linked);
      expect(_textOffset(tester), 0);
      // The guide's first passage, whose lines open the text.
      final pane = _pane(tester);
      // Down to the first passage, a little at a time.
      for (var i = 0; i < 20; i++) {
        if (pane.items.linesOf(pane.anchorItem!).isNotEmpty) break;
        await tester.drag(_guideList, const Offset(0, -40));
        await settle(tester);
      }
      expect(
        pane.items.linesOf(pane.anchorItem!),
        _guide.sections[0].passages[0].lines,
      );
      expect(_textOffset(tester), 0);

      // A short text drag within the passage the guide shows.
      final guide = _guidePlace(tester);
      await tester.drag(_textView, const Offset(0, -40));
      await settle(tester);
      expect(_guidePlace(tester), guide);
      await _drain(tester);
    });

    testWidgets('a pane moved some other way is matched again: a nudge of '
        'the guide within its passage brings the text back', (tester) async {
      await _pump(tester, prefs: linked);
      await tester.drag(_guideList, const Offset(0, -5000));
      await settle(tester);
      final line = guideAnchorLine(tester);
      expect(textTop(tester, line), closeTo(0.25, 0.01));
      // The text moved elsewhere, not by the reader.
      scope(tester).alignLine(
        _guide.sections.last.passages.last.lines.last,
        alignment: 0.5,
        animate: false,
      );
      await tester.pumpAndSettle();
      expect(inText(tester, line), isFalse);
      // A nudge of the guide within the same passage.
      await tester.drag(_guideList, const Offset(0, 30));
      await settle(tester);
      expect(guideAnchorLine(tester), line);
      expect(textTop(tester, line), closeTo(0.25, 0.01));
      await _drain(tester);
    });

    testWidgets('after a line tap moved the guide, a small text drag within '
        'its passage brings the guide back to it', (tester) async {
      await _pump(tester, prefs: linked, size: const Size(1400, 1000));
      await tester.drag(_textView, const Offset(0, -500));
      await settle(tester);
      final pane = _pane(tester);
      final p = textAnchorItem(tester);
      expect(pane.topOf(p), closeTo(0.15, 0.01));
      // A line of another passage, wholly in view, tapped: the guide shows
      // its passage.
      final v = scope(tester).view.value;
      final other = v.visible.keys.firstWhere((l) {
        final i = pane.items.itemOfLine(l);
        return i != null &&
            i != p &&
            v.visible[l]!.top > 0 &&
            v.visible[l]!.bottom < 1;
      });
      await tester.tap(textLine(other));
      await settle(tester);
      await _drain(tester);
      // A small drag of the text by hand, its anchor still in that passage.
      final before = _textOffset(tester);
      await tester.drag(_textView, const Offset(0, -60));
      await settle(tester);
      expect(_textOffset(tester), greaterThan(before));
      expect(textAnchorItem(tester), p);
      expect(pane.topOf(p), closeTo(0.15, 0.01));
      await _drain(tester);
    });

    testWidgets('a wheel leads: on the guide the text follows, on the text '
        'the guide does', (tester) async {
      await _pump(tester, prefs: linked);
      Future<void> wheel(Finder f, double dy) async {
        tester.binding.handlePointerEvent(
          PointerScrollEvent(
            position: tester.getCenter(f),
            scrollDelta: Offset(0, dy),
          ),
        );
        await settle(tester);
      }

      for (var i = 0; i < 5; i++) {
        await wheel(_guideList, 600);
      }
      final line = guideAnchorLine(tester);
      expect(_textOffset(tester), greaterThan(0));
      expect(textTop(tester, line), closeTo(0.25, 0.01));

      await wheel(_textView, 1200);
      final pane = _pane(tester);
      expect(pane.topOf(textAnchorItem(tester)), closeTo(0.15, 0.01));
      await _drain(tester);
    });

    testWidgets('touching the other pane mid-move stops the move and takes '
        'the lead', (tester) async {
      await _pump(tester, prefs: linked);
      await tester.drag(_textView, const Offset(0, -1500));
      // The wait over, the guide's move under way.
      await tester.pump(const Duration(milliseconds: 260));
      await tester.pump(const Duration(milliseconds: 50));
      final target = textAnchorItem(tester);
      final pane = _pane(tester);
      final moving = _guidePlace(tester);
      await tester.pump(const Duration(milliseconds: 16));
      expect(_guidePlace(tester), isNot(moving));
      final text = _textOffset(tester);
      final touch = await tester.startGesture(tester.getCenter(_guideList));
      await tester.pump(const Duration(milliseconds: 16));
      final held = _guidePlace(tester);
      await tester.pump(const Duration(milliseconds: 200));
      expect(_guidePlace(tester), held);
      expect(pane.topOf(target), isNot(closeTo(0.15, 0.01)));
      await touch.up();
      await settle(tester);
      expect(_guidePlace(tester), held);
      // A touch alone moves nothing.
      expect(_textOffset(tester), text);
      // Dragged from there, the guide leads.
      await tester.drag(_guideList, const Offset(0, -5000));
      await settle(tester);
      final line = guideAnchorLine(tester);
      expect(textTop(tester, line), closeTo(0.25, 0.01));
      await _drain(tester);
    });

    testWidgets('turning the link off lets the text\'s hold go', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        prefs: linked,
        playing: (class058, const Duration(seconds: 10)),
      );
      await tester.drag(_guideList, const Offset(0, -5000));
      await settle(tester);
      expect(scope(tester).followPaused.value, isTrue);
      await tester.tap(find.byKey(const ValueKey('study-link')));
      await tester.pumpAndSettle();
      expect(container.read(studyScrollTogetherPref.provider), isFalse);
      expect(scope(tester).followPaused.value, isFalse);
      // The text follows the class again.
      _player(container).at(const Duration(seconds: 1700));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(inText(tester, 'q3unnzaj'), isTrue);
      await _drain(tester);
    });

    testWidgets('the marked contents row lets the text\'s hold go', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        prefs: linked,
        playing: (class058, const Duration(seconds: 10)),
      );
      await tester.drag(_guideList, const Offset(0, -5000));
      await settle(tester);
      expect(_pane(tester).isFollowPaused, isTrue);
      expect(scope(tester).followPaused.value, isTrue);
      await _openContents(tester);
      final marked = _markedRows(tester);
      expect(marked, hasLength(1));
      await _tapRow(tester, _contentsRow(marked.single));
      await settle(tester);
      expect(_pane(tester).isFollowPaused, isFalse);
      expect(scope(tester).followPaused.value, isFalse);
      _player(container).at(const Duration(seconds: 1700));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(inText(tester, 'q3unnzaj'), isTrue);
      await _drain(tester);
    });

    testWidgets('a line being read, tapped, lets the text\'s hold go', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        prefs: linked,
        playing: (class058, const Duration(seconds: 10)),
      );
      await tester.drag(_guideList, const Offset(0, -5000));
      await settle(tester);
      expect(scope(tester).followPaused.value, isTrue);
      // The line being read brought into view by the plugin's own
      // alignment (not by the reader, which would let go as well).
      scope(tester).alignLine('5ep26cuz', alignment: 0.1, animate: false);
      await tester.pumpAndSettle();
      expect(scope(tester).followPaused.value, isTrue);
      await tester.tapAt(
        tester.getTopLeft(textLine('5ep26cuz')) + const Offset(100, 20),
      );
      await settle(tester);
      expect(_pane(tester).isFollowPaused, isFalse);
      expect(scope(tester).followPaused.value, isFalse);
      _player(container).at(const Duration(seconds: 1700));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(inText(tester, 'q3unnzaj'), isTrue);
      await _drain(tester);
    });

    testWidgets('while a class plays, a text drag pauses the guide, which '
        'resumes when the text\'s own following does', (tester) async {
      await _pump(
        tester,
        prefs: linked,
        playing: (class058, const Duration(seconds: 10)),
      );
      expect(_blockInView(tester, 0), isTrue);
      await tester.drag(_textView, const Offset(0, -1500));
      await settle(tester);
      final pane = _pane(tester);
      expect(pane.topOf(textAnchorItem(tester)), closeTo(0.15, 0.01));
      expect(pane.isFollowPaused, isTrue);
      expect(find.byKey(TestKeys.nowPlayingChip), findsOneWidget);
      // Still held within the text's quiet window.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(pane.isFollowPaused, isTrue);
      // The window over, the text catches up, and so does the guide.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(inText(tester, '5ep26cuz'), isTrue);
      expect(pane.isFollowPaused, isFalse);
      expect(_blockInView(tester, 0), isTrue);
      await _drain(tester);
    });

    testWidgets('while a class plays, a guide drag holds the text past its '
        'quiet window until the chip resumes both', (tester) async {
      final container = await _pump(
        tester,
        prefs: linked,
        playing: (class058, const Duration(seconds: 10)),
      );
      await tester.drag(_guideList, const Offset(0, -5000));
      await settle(tester);
      expect(_pane(tester).isFollowPaused, isTrue);
      final line = guideAnchorLine(tester);
      expect(textTop(tester, line), closeTo(0.25, 0.01));
      expect(scope(tester).followPaused.value, isTrue);
      final text = _textOffset(tester);
      _player(container).at(const Duration(seconds: 40));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(_textOffset(tester), text);

      await tester.tap(find.byKey(TestKeys.nowPlayingChip));
      await tester.pumpAndSettle();
      expect(scope(tester).followPaused.value, isFalse);
      expect(_pane(tester).isFollowPaused, isFalse);
      expect(inText(tester, 'mhpqr22q'), isTrue);
      expect(_blockInView(tester, 0), isTrue);
      await _drain(tester);
    });

    testWidgets('follow along moving the text moves nothing else', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        prefs: linked,
        playing: (class058, const Duration(seconds: 10)),
      );
      _player(container).at(const Duration(seconds: 1700));
      await tester.pumpAndSettle();
      await settle(tester);
      expect(inText(tester, 'q3unnzaj'), isTrue);
      // The guide followed by itself: the block at 15%, nothing paused.
      expect(_pane(tester).isFollowPaused, isFalse);
      expect(
        _blockTop(tester, 5),
        closeTo(tester.getSize(_guideList).height * 0.15 + 14, 2),
      );
      expect(scope(tester).followPaused.value, isFalse);
      await _drain(tester);
    });

    testWidgets('a line tapped in the text still moves only the guide', (
      tester,
    ) async {
      await _pump(tester, prefs: linked);
      final far = _guide.sections.last.passages.last.lines.first;
      await tester.ensureVisible(textLine(far));
      await tester.pumpAndSettle();
      final text = _textOffset(tester);
      await tester.tap(textLine(far));
      await settle(tester);
      final pane = _pane(tester);
      expect(pane.topOf(pane.items.itemOfLine(far)!), closeTo(0.15, 0.01));
      final guide = _guidePlace(tester);
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      expect(_textOffset(tester), text);
      expect(_guidePlace(tester), guide);
      await _drain(tester);
    });

    testWidgets('a contents row shown in the guide aligns the text', (
      tester,
    ) async {
      await _pump(tester, prefs: linked);
      await _openContents(tester);
      await _tapRow(tester, _film);
      await settle(tester);
      final pane = _pane(tester);
      final block = pane.items.itemOfBlock(4)!;
      expect(pane.topOf(block), closeTo(0.15, 0.01));
      final order = scope(tester).view.value.order;
      final line = pane.items.linesOf(block).firstWhere(order.contains);
      expect(textTop(tester, line), closeTo(0.25, 0.01));
      await _drain(tester);
    });
  });

  group('a play from the guide keeps its place', () {
    /// Taps [button] with the player's latency ([_SlowSeeks]): for half a
    /// second it still reports where it was, ticking on from [old], then
    /// the seek lands. The top of [track] (by default the button) within
    /// the guide's list on every frame, from before the tap until all is
    /// settled (null where it isn't built).
    Future<List<double?>> playWithLatency(
      WidgetTester tester,
      ProviderContainer c,
      Finder button, {
      required Duration old,
      Finder? track,
    }) async {
      final f = track ?? button;
      final list = tester.getRect(_guideList).top;
      double? top() =>
          f.evaluate().isEmpty ? null : tester.getTopLeft(f.first).dy - list;
      final tops = <double?>[top()];
      await tester.tap(button.first);
      for (var i = 0; i < 10; i++) {
        _player(c).at(old + Duration(milliseconds: 50 * i));
        await tester.pump(const Duration(milliseconds: 50));
        tops.add(top());
      }
      (_player(c) as _SlowSeeks).land();
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        tops.add(top());
      }
      await tester.pumpAndSettle();
      tops.add(top());
      return tops;
    }

    void expectStill(List<double?> tops) {
      expect(tops.first, isNotNull);
      for (final (i, t) in tops.indexed) {
        expect(t, isNotNull, reason: 'frame $i: not built ($tops)');
        expect(t!, closeTo(tops.first!, 1), reason: 'frame $i ($tops)');
      }
    }

    testWidgets('a block\'s play: the block stays where it was, the guide '
        'never goes back to the old block, no "Now reading" above it', (
      tester,
    ) async {
      final c = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 10)),
        player: _SlowSeeks.new,
      );
      final button = find.bySemanticsLabel('Play from 4:28');
      await _scrollTo(tester, button);
      expect(_pane(tester).isFollowPaused, isTrue);
      var sawOld = false;
      final tops = await playWithLatency(
        tester,
        c,
        button,
        old: const Duration(seconds: 10),
      );
      expectStill(tops);
      sawOld = _blockInView(tester, 0);
      expect(sawOld, isFalse);
      expect(
        find.descendant(
          of: _block(4),
          matching: find.byType(NowReadingPhrases),
        ),
        findsNothing,
      );
      expect(_currentBlocks(tester), [4]);
      expect(_pane(tester).isFollowPaused, isFalse);
      expect(find.byType(NowPlayingChip), findsNothing);
      expect(_pane(tester).hasFocus, isTrue);
      await _drain(tester);
    });

    testWidgets('a phrase\'s play: its row stays put through its block; '
        'after the block, following goes on', (tester) async {
      final c = await _pump(
        tester,
        player: _SlowSeeks.new,
        playing: (class058, const Duration(seconds: 10)),
      );
      final button = find.bySemanticsLabel('Play from 4:17');
      await _scrollTo(tester, button);
      final tops = await playWithLatency(
        tester,
        c,
        button,
        old: const Duration(seconds: 10),
      );
      expectStill(tops);
      final list = tester.getRect(_guideList).top;
      double top() => tester.getTopLeft(button.first).dy - list;
      // Said, and on through its block: still where it was.
      for (final s in [262, 266]) {
        _player(c).at(Duration(seconds: s));
        await tester.pumpAndSettle();
        expect(top(), closeTo(tops.first!, 1), reason: 'at ${s}s');
      }
      // The next block: the focus is over, following goes on to it.
      _player(c).at(const Duration(seconds: 270));
      await tester.pumpAndSettle();
      expect(_pane(tester).hasFocus, isFalse);
      expect(_pane(tester).isFollowPaused, isFalse);
      expect(_currentBlocks(tester), [4]);
      expect(button, findsNothing);
      expect(_block(4), findsOneWidget);
      await _drain(tester);
    });

    testWidgets('following, not paused: the current block played stays put, '
        'the translation of the line being read kept as it is', (tester) async {
      final c = await _pump(
        tester,
        player: _SlowSeeks.new,
        playing: (class058, const Duration(seconds: 170)),
      );
      expect(_pane(tester).isFollowPaused, isFalse);
      // The current block's own button, in view, under the translation of
      // the line being read.
      expect(_blockInView(tester, 1), isTrue);
      final echoes = find.byType(NowReadingPhrases);
      final button = find.descendant(
        of: _block(1),
        matching: find.byType(GuidePlayButton),
      );
      expect(button, findsOneWidget);
      final echoCount = echoes.evaluate().length;
      final tops = await playWithLatency(
        tester,
        c,
        button,
        old: const Duration(seconds: 170),
      );
      expectStill(tops);
      expect(echoes.evaluate().length, echoCount);
      await _drain(tester);
    });

    testWidgets('a section title\'s play: the title stays put', (tester) async {
      final c = await _pump(
        tester,
        player: _SlowSeeks.new,
        playing: (class058, const Duration(seconds: 10)),
      );
      final title = find.widgetWithText(SectionTitle, _guide.sections[1].title);
      await _scrollTo(tester, title);
      final button = find.descendant(
        of: title,
        matching: find.byType(PlayPill),
      );
      expect(button, findsOneWidget);
      final tops = await playWithLatency(
        tester,
        c,
        button,
        old: const Duration(seconds: 10),
        track: title,
      );
      expectStill(tops);
      await _drain(tester);
    });

    testWidgets('a block of a class not yet loaded: it stays put while the '
        'class loads, never showing that class\'s first block', (tester) async {
      final c = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 10)),
      );
      final button = find.bySemanticsLabel('Play class 059 from 0:19');
      await _scrollTo(tester, button);
      final list = tester.getRect(_guideList).top;
      final track = _block(8);
      double? top() =>
          track.evaluate().isEmpty ? null : tester.getTopLeft(track).dy - list;
      final before = top()!;
      await tester.tap(button);
      // The class loads (at zero) before the seek lands.
      _player(c).loading(true);
      _player(c).at(Duration.zero);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(top(), closeTo(before, 1));
      }
      _player(c).loading(false);
      await tester.pump(const Duration(milliseconds: 50));
      expect(top(), closeTo(before, 1));
      _player(c).at(const Duration(milliseconds: 19800));
      await tester.pumpAndSettle();
      expect(top(), closeTo(before, 1));
      expect(_currentBlocks(tester), [8]);
      await _drain(tester);
    });

    testWidgets('a play from the text ends the focus: following resumes', (
      tester,
    ) async {
      final c = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 10)),
      );
      final button = find.bySemanticsLabel('Play from 4:28');
      await _scrollTo(tester, button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(_pane(tester).hasFocus, isTrue);
      final line = find.byType(LinePlayButton).first;
      await tester.ensureVisible(line);
      await tester.pumpAndSettle();
      expect(_pane(tester).hasFocus, isTrue);
      await tester.tap(line);
      await tester.pumpAndSettle();
      expect(_pane(tester).hasFocus, isFalse);
      expect(_pane(tester).isFollowPaused, isFalse);
      expect(c.read(playbackProvider).position.inSeconds, 7);
      expect(_blockInView(tester, 0), isTrue);
      await _drain(tester);
    });

    testWidgets('a scroll by hand ends the focus and pauses following', (
      tester,
    ) async {
      final c = await _pump(
        tester,
        playing: (class058, const Duration(seconds: 10)),
      );
      final button = find.bySemanticsLabel('Play from 4:28');
      await _scrollTo(tester, button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.drag(_guideList, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(_pane(tester).hasFocus, isFalse);
      expect(_pane(tester).isFollowPaused, isTrue);
      final place = _guidePlace(tester);
      _player(c).at(const Duration(seconds: 400));
      await tester.pumpAndSettle();
      expect(_guidePlace(tester), place);
      await _drain(tester);
    });

    testWidgets('the focus over with the next block in view: no scroll to it', (
      tester,
    ) async {
      final c = await _pump(
        tester,
        size: const Size(400, 2600),
        playing: (class058, const Duration(seconds: 10)),
      );
      final start = _guide.blocks[3].main!.start!;
      final t = start.floor();
      final label = '${t ~/ 60}:${(t % 60).toString().padLeft(2, '0')}';
      final button = find.bySemanticsLabel('Play from $label');
      await _scrollTo(tester, button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(_pane(tester).hasFocus, isTrue);
      // The block after it is in view.
      expect(_blockInView(tester, 4), isTrue);
      final place = _guidePlace(tester);
      _player(c).at(Duration(milliseconds: (_entryStart(4) * 1000).ceil()));
      await tester.pumpAndSettle();
      expect(_pane(tester).hasFocus, isFalse);
      expect(_currentBlocks(tester), [4]);
      // Following doesn't move the list there (the translation of the line
      // being read moving to the block may still reflow it a little).
      expect(_blockInView(tester, 4), isTrue);
      expect(_guidePlace(tester)!.$1, place!.$1);
      await _drain(tester);
    });
  });
}
