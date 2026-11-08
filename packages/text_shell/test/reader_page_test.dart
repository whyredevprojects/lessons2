import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/pages/chapter_reader_page.dart';
import 'package:text_shell/src/reader/chapter_text.dart';
import 'package:text_shell/src/reader/class_sheet.dart';
import 'package:text_shell/src/widgets/from_start_bar.dart';
import 'package:text_shell/text_shell.dart';
import 'package:ui/ui.dart';

/// A digit-free name for line [i] (digits are stripped from line text).
String _name(int i) =>
    'שורה ${String.fromCharCode(0x05D0 + i % 22)}${i >= 22 ? 'ת' : ''}';

/// 30 one-line sections, so the text scrolls.
final _chapter = <TextNode>[
  TextNode(
    label: 'הקדמה',
    children: [
      const TextLine(id: 'l0', text: 'שורה ראשונה1 של הפרק'),
      const TextLine(id: 'l1', text: 'שורה שניה'),
      for (var i = 2; i < 30; i++)
        TextNode(
          children: [TextLine(id: 'l$i', text: _name(i))],
        ),
    ],
  ),
];

/// [_chapter]'s lines with no section labels (a book without them).
final _unlabelled = <TextNode>[TextNode(children: _chapter.single.children)];

ChapterAlignmentsLecture _lecture(String id, String series) =>
    ChapterAlignmentsLecture(
      id: id,
      url: 'u/$id',
      title: 'Part $id',
      seriesId: series,
      series: 'Teacher $series',
      part: '',
      durationSeconds: 1000,
      alignment: '',
    );

ChapterAlignmentsRef _ref(int lecture, double start, double end) =>
    ChapterAlignmentsRef(
      lecture: lecture,
      startSeconds: start,
      endSeconds: end,
      confidence: 1,
    );

final _alignments = ChapterAlignments(
  chapter: 'chapter_01',
  lectures: [_lecture('A', '0'), _lecture('B', '7')],
  lines: [
    ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 10, 20)]),
    ChapterAlignmentsLine(lineId: 'l2', refs: [_ref(0, 20, 30)]),
    ChapterAlignmentsLine(lineId: 'l25', refs: [_ref(0, 30, 40)]),
    ChapterAlignmentsLine(lineId: 'l3', refs: [_ref(1, 5, 9)]),
  ],
);

/// Class A reads its first line (l1) after a 64 s intro; class B's first
/// line (l3) comes 12 s in.
final _withIntros = ChapterAlignments(
  chapter: 'chapter_01',
  lectures: [_lecture('A', '0').withStart(0), _lecture('B', '0').withStart(0)],
  lines: [
    ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 64, 70)]),
    ChapterAlignmentsLine(lineId: 'l2', refs: [_ref(0, 90, 100)]),
    ChapterAlignmentsLine(lineId: 'l3', refs: [_ref(1, 12, 20)]),
  ],
);

extension on ChapterAlignmentsLecture {
  ChapterAlignmentsLecture withStart(double start) => ChapterAlignmentsLecture(
    id: this.id,
    url: this.url,
    title: this.title,
    seriesId: this.seriesId,
    series: this.series,
    part: this.part,
    durationSeconds: this.durationSeconds,
    alignment: this.alignment,
    chapterStartSeconds: start,
  );
}

class _Source implements TextSource {
  _Source({this.aligned = true, this.alignments, this.text});

  final bool aligned;
  final ChapterAlignments? alignments;

  /// Every chapter's text; [_chapter] when null.
  final List<TextNode>? text;

  @override
  Future<List<String>> chapterKeys() async => ['chapter_01', 'chapter_02'];

  @override
  Future<Chapter> chapter(String key) async => text ?? _chapter;

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async =>
      aligned ? alignments ?? _alignments : null;
}

class _Content implements ContentDataSource {
  _Content({this.missing = const {}});

  /// Classes not in the catalog.
  final Set<String> missing;

  /// Lookups held until completed (a slow catalog).
  final gates = <String, Completer<void>>{};

  @override
  Future<Lecture> getLecture(String id) async {
    await gates[id]?.future;
    return _lectureOf(id);
  }

  Lecture _lectureOf(String id) => missing.contains(id)
      ? throw StateError('no $id')
      : Lecture(
          id: id,
          title: id,
          durationSeconds: 1000,
          representations: [
            MediaRepresentation(
              id: '${id}_a',
              url: 'u/$id',
              type: 'audio/mpeg',
            ),
          ],
        );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A player that "plays" at once from where it is loaded.
class _FakePlayback extends PlaybackNotifier {
  @override
  PlaybackState build() => const PlaybackState();

  @override
  Future<void> load(
    Lecture lecture, {
    String? seriesId,
    Duration? startAt,
    bool startPlaying = true,
  }) async {
    state = PlaybackState(
      currentLecture: lecture,
      isPlaying: startPlaying,
      position: startAt ?? Duration.zero,
    );
  }

  @override
  Future<void> seek(Duration position) async =>
      state = state.copyWith(position: position);

  @override
  Future<void> play() async => state = state.copyWith(isPlaying: true);

  void at(Duration position) => state = state.copyWith(position: position);

  void pauseNow() => state = state.copyWith(isPlaying: false);

  void loading(bool on) => state = state.copyWith(isLoading: on);
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  bool aligned = true,
  ChapterAlignments? alignments,
  String? lineId,
  ReadingPlace? lastRead,
  FakeDownloadService? downloads,
  FakeUserStateDataSource? userState,
  Set<String> missing = const {},
  _Content? content,
  (String, Duration)? playing,
  double width = 420,
  bool themed = false,
  List<TextNode>? text,
  bool showSectionHeadings = true,
}) async {
  final fakeDownloads = downloads ?? FakeDownloadService();
  final settings = MemoryTextSettingsStore();
  await settings.write(
    TextSettings(lastRead: lastRead, showSectionHeadings: showSectionHeadings),
  );
  tester.view.physicalSize = Size(width, 860);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      ...textShellOverrides(
        source: _Source(aligned: aligned, alignments: alignments, text: text),
        settings: settings,
        title: 'T',
      ),
      contentDataSourceProvider.overrideWithValue(
        content ?? _Content(missing: missing),
      ),
      playbackProvider.overrideWith(_FakePlayback.new),
      downloadServiceProvider.overrideWithValue(fakeDownloads),
      userStateDataSourceProvider.overrideWithValue(
        userState ?? FakeUserStateDataSource(),
      ),
      allDownloadsProvider.overrideWith((ref) => fakeDownloads.watchAll()),
    ],
  );
  addTearDown(container.dispose);
  if (playing != null) {
    // A class already playing, started away from the text.
    final (id, at) = playing;
    await container
        .read(playbackProvider.notifier)
        .load(
          await container.read(contentDataSourceProvider).getLecture(id),
          startAt: at,
        );
  }
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: Consumer(
        builder: (context, ref, _) {
          final t = themed
              ? textShellThemes(ref.watch(appearanceModeProvider))
              : null;
          return MaterialApp(
            theme: t?.theme,
            darkTheme: t?.darkTheme,
            themeMode: t?.themeMode ?? ThemeMode.system,
            home: Scaffold(
              body: ChapterReaderPage(chapterKey: 'chapter_01', lineId: lineId),
              bottomNavigationBar: const FromStartBar(),
            ),
          );
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

/// Whether line [id] is drawn as under discussion (its side border).
bool _isCurrent(WidgetTester tester, String id) {
  final box = tester.widget<AnimatedContainer>(
    find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is ReaderLineView && w.line.id == id,
        skipOffstage: false,
      ),
      matching: find.byType(AnimatedContainer),
      skipOffstage: false,
    ),
  );
  final border =
      (box.decoration! as BoxDecoration).border! as BorderDirectional;
  return border.start.color == readerAccent;
}

/// The text drawn on screen, one entry per rich text (semantics-only
/// labels left out).
List<String> _drawn(WidgetTester tester) => [
  for (final w in tester.widgetList<RichText>(
    find.byType(RichText, skipOffstage: false),
  ))
    w.text.toPlainText(includeSemanticsLabels: false),
];

/// The line whose text ends with [text] (after any play button).
Finder _lineText(String text) =>
    find.textContaining(RegExp('${RegExp.escape(text)}\$'), findRichText: true);

void main() {
  testWidgets('renders numbered sections with digits stripped', (tester) async {
    await _pump(tester);
    expect(find.text('Chapter 1'), findsOneWidget);
    expect(_lineText('שורה ראשונה של הפרק'), findsOneWidget);
    expect(find.text('1.2', findRichText: true), findsOneWidget);
    // Play buttons on the aligned lines (l1, l2, l3, l25).
    expect(find.byType(LinePlayButton), findsNWidgets(4));
  });

  testWidgets('no alignment: plain text, no play buttons or teacher', (
    tester,
  ) async {
    await _pump(tester, aligned: false);
    expect(_lineText('שורה שניה'), findsOneWidget);
    expect(find.byType(LinePlayButton), findsNothing);
    expect(find.byKey(const ValueKey('reader-follow-along')), findsNothing);
  });

  testWidgets('play button plays the line, follow along highlights it', (
    tester,
  ) async {
    final container = await _pump(tester);
    await tester.tap(find.byType(LinePlayButton).first);
    await tester.pumpAndSettle();
    final state = container.read(playbackProvider);
    expect(state.currentLecture?.id, 'A');
    expect(state.position, const Duration(seconds: 10));
    expect(container.read(followedChapterProvider), 'chapter_01');
    expect(_isCurrent(tester, 'l1'), isTrue);
    expect(_isCurrent(tester, 'l2'), isFalse);

    // Position moves on: the next line is current, and a far one scrolls in.
    final fake = container.read(playbackProvider.notifier) as _FakePlayback;
    fake.at(const Duration(seconds: 21));
    await tester.pumpAndSettle();
    expect(_isCurrent(tester, 'l1'), isFalse);
    expect(_isCurrent(tester, 'l2'), isTrue);
    expect(_lineText(_name(25)).hitTestable(), findsNothing);
    fake.at(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(_isCurrent(tester, 'l25'), isTrue);
    expect(_lineText(_name(25)).hitTestable(), findsOneWidget);
  });

  testWidgets('follow along off: no highlight, tapping text does nothing', (
    tester,
  ) async {
    final container = await _pump(tester);
    await container.read(textSettingsProvider.notifier).setFollowAlong(false);
    await tester.pumpAndSettle();
    await tester.tap(_lineText('שורה שניה'));
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).currentLecture, isNull);
    await tester.tap(find.byType(LinePlayButton).first);
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).currentLecture?.id, 'A');
    expect(_isCurrent(tester, 'l1'), isFalse);
  });

  testWidgets('follow along on: tapping an aligned line plays it', (
    tester,
  ) async {
    final container = await _pump(tester);
    await tester.tap(_lineText(_name(2)));
    await tester.pumpAndSettle();
    expect(
      container.read(playbackProvider).position,
      const Duration(seconds: 20),
    );
  });

  testWidgets('teacher picker saves the choice; fallback is noted', (
    tester,
  ) async {
    final container = await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('reader-teacher')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<ChapterSeries>, 'Teacher 7'),
    );
    await tester.pumpAndSettle();
    expect(container.read(textSettingsProvider).preferredSeriesId, '7');
    // Teacher 7 has no class on l1: Teacher 0's plays, with a note.
    await tester.tap(find.byType(LinePlayButton).first);
    await tester.pump();
    await tester.pump();
    expect(container.read(playbackProvider).currentLecture?.id, 'A');
    expect(
      find.text(
        'Your teacher has no class on this line; playing Teacher 0: '
        'Part A.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('reading options change the saved scale, live in a sheet', (
    tester,
  ) async {
    final container = await _pump(tester);
    // The size controls live behind the toolbar's "Aa" button.
    expect(find.byTooltip('Larger text'), findsNothing);
    await tester.tap(find.byTooltip('Reading options'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    await tester.tap(find.byTooltip('Larger text'));
    await tester.pumpAndSettle();
    expect(container.read(textSettingsProvider).fontScale, closeTo(1.1, 1e-9));
    // The sheet stays open and shows the new size.
    expect(find.text('110%'), findsOneWidget);
    await tester.tap(find.byTooltip('Smaller text'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Smaller text'));
    await tester.pumpAndSettle();
    expect(container.read(textSettingsProvider).fontScale, closeTo(0.9, 1e-9));
  });

  group('section headings', () {
    final headings = find.byKey(const ValueKey('reading-headings'));

    Future<void> openOptions(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Reading options'));
      await tester.pumpAndSettle();
    }

    testWidgets('hidden from reading options: saved, the label goes, the '
        'number and indent go too, screen readers still get it', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final container = await _pump(tester);
      expect(_drawn(tester), contains('1  הקדמה'));
      await openOptions(tester);
      expect(find.text('Section headings'), findsOneWidget);
      expect(tester.widget<SwitchListTile>(headings).value, isTrue);
      await tester.tap(headings);
      await tester.pumpAndSettle();
      expect(container.read(textSettingsProvider).showSectionHeadings, isFalse);
      expect(_drawn(tester).where((t) => t.contains('הקדמה')), isEmpty);
      expect(_drawn(tester), isNot(contains('1')));
      expect(find.bySemanticsLabel(RegExp('הקדמה')), findsWidgets);
      // The sheet stays open, showing the new value; shown again.
      expect(tester.widget<SwitchListTile>(headings).value, isFalse);
      await tester.tap(headings);
      await tester.pumpAndSettle();
      expect(container.read(textSettingsProvider).showSectionHeadings, isTrue);
      expect(_drawn(tester), contains('1  הקדמה'));
      handle.dispose();
    });

    testWidgets('a saved choice applies when the chapter opens', (
      tester,
    ) async {
      await _pump(tester, showSectionHeadings: false);
      expect(_drawn(tester).where((t) => t.contains('הקדמה')), isEmpty);
      expect(_drawn(tester), isNot(contains('1.2')));
      // No nesting indent: a nested section's line starts where the
      // section above's does.
      expect(
        tester.getTopRight(_lineText(_name(2))).dx,
        tester.getTopRight(_lineText('שורה שניה')).dx,
      );
    });

    testWidgets('a book without labels offers no switch', (tester) async {
      await _pump(tester, text: _unlabelled);
      await openOptions(tester);
      expect(find.byTooltip('Larger text'), findsOneWidget);
      expect(headings, findsNothing);
    });

    testWidgets('hidden, the switch stays reachable to show them again', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        text: _unlabelled,
        showSectionHeadings: false,
      );
      await openOptions(tester);
      expect(headings, findsOneWidget);
      await tester.tap(headings);
      await tester.pumpAndSettle();
      expect(container.read(textSettingsProvider).showSectionHeadings, isTrue);
    });
  });

  testWidgets('reading options save the app-wide look', (tester) async {
    final userState = FakeUserStateDataSource();
    final container = await _pump(tester, userState: userState);
    await tester.tap(find.byTooltip('Reading options'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('appearance-paper')));
    await tester.pumpAndSettle();
    expect(userState.current.appearance, 'paper');
    expect(container.read(appearanceModeProvider), AppearanceMode.paper);
  });

  testWidgets('on a wide screen, reading options open as a popover', (
    tester,
  ) async {
    final container = await _pump(tester, width: 1000);
    await tester.tap(find.byTooltip('Reading options'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    await tester.tap(find.byTooltip('Larger text'));
    await tester.pumpAndSettle();
    expect(container.read(textSettingsProvider).fontScale, closeTo(1.1, 1e-9));
    expect(find.text('110%'), findsOneWidget);
  });

  testWidgets('the popover stays open while the look changes', (tester) async {
    final container = await _pump(tester, width: 1000, themed: true);
    await tester.tap(find.byTooltip('Reading options'));
    await tester.pumpAndSettle();
    for (final mode in ['paper', 'dark', 'light', 'paper']) {
      await tester.tap(find.byKey(ValueKey('appearance-$mode')));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('appearance-$mode')), findsOneWidget);
      expect(container.read(appearanceModeProvider).name, mode);
    }
  });

  testWidgets('opens at ?line=, marks it and saves the place', (tester) async {
    final container = await _pump(tester, lineId: 'l27');
    expect(_lineText(_name(27)).hitTestable(), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(
      container.read(textSettingsProvider).lastRead,
      const ReadingPlace('chapter_01', 'l27'),
    );
  });

  testWidgets('opening without a line keeps a precise place in the chapter', (
    tester,
  ) async {
    final container = await _pump(
      tester,
      lastRead: const ReadingPlace('chapter_01', 'l27'),
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(
      container.read(textSettingsProvider).lastRead,
      const ReadingPlace('chapter_01', 'l27'),
    );
  });

  testWidgets('opening another chapter records it', (tester) async {
    final container = await _pump(
      tester,
      lastRead: const ReadingPlace('chapter_09', 'x'),
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(
      container.read(textSettingsProvider).lastRead,
      const ReadingPlace('chapter_01'),
    );
  });

  /// The play button of line [id].
  Finder playButtonOf(String id) => find.descendant(
    of: find.byWidgetPredicate(
      (w) => w is ReaderLineView && w.line.id == id,
      skipOffstage: false,
    ),
    matching: find.byType(LinePlayButton),
    skipOffstage: false,
  );

  /// The hint on line [id]'s button: set when it plays another class.
  String? hintOf(WidgetTester tester, String id) =>
      tester.widget<LinePlayButton>(playButtonOf(id)).markHint;

  testWidgets('a chosen class: other lines are marked, play another class '
      'and say so', (tester) async {
    final container = await _pump(tester);
    // No class chosen yet: only the line Teacher 0 has no class on is marked.
    expect(hintOf(tester, 'l1'), isNull);
    expect(hintOf(tester, 'l3'), 'Your teacher has no class on this line');
    await tester.tap(playButtonOf('l1'));
    await tester.pump();
    await tester.pump();
    expect(container.read(playbackProvider).currentLecture?.id, 'A');
    // Class A is chosen now: l3 (only class B) is marked, l2 is not.
    expect(find.text('Part A'), findsOneWidget); // the class picker
    expect(hintOf(tester, 'l2'), isNull);
    expect(hintOf(tester, 'l3'), 'Your teacher has no class on this line');
    await tester.ensureVisible(playButtonOf('l3'));
    await tester.tap(playButtonOf('l3'));
    await tester.pump();
    await tester.pump();
    expect(container.read(playbackProvider).currentLecture?.id, 'B');
    expect(
      find.text(
        'Your teacher has no class on this line; playing Teacher 7: '
        'Part B.',
      ),
      findsOneWidget,
    );
    // Now class B is chosen: l1 is the marked one.
    expect(hintOf(tester, 'l3'), isNull);
    expect(hintOf(tester, 'l1'), 'Your teacher has no class on this line');
  });

  testWidgets('a chosen class: lines another class of its teacher reads '
      'play that class, unmarked and without a note', (tester) async {
    // Teacher 0 reads l1 in class A and l2 in class C; Teacher 7 reads l3.
    final container = await _pump(
      tester,
      alignments: ChapterAlignments(
        chapter: 'chapter_01',
        lectures: [_lecture('A', '0'), _lecture('C', '0'), _lecture('B', '7')],
        lines: [
          ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 10, 20)]),
          ChapterAlignmentsLine(
            lineId: 'l2',
            refs: [_ref(2, 40, 50), _ref(1, 20, 30)],
          ),
          ChapterAlignmentsLine(lineId: 'l3', refs: [_ref(2, 5, 9)]),
        ],
      ),
    );
    await tester.tap(playButtonOf('l1'));
    await tester.pump();
    await tester.pump();
    expect(container.read(playbackProvider).currentLecture?.id, 'A');
    // Class A is chosen: l2 (Teacher 0's class C, before Teacher 7's B) is
    // not marked; l3 (only Teacher 7) is.
    expect(hintOf(tester, 'l2'), isNull);
    expect(hintOf(tester, 'l3'), 'Your teacher has no class on this line');
    await tester.tap(playButtonOf('l2'));
    await tester.pump();
    await tester.pump();
    expect(container.read(playbackProvider).currentLecture?.id, 'C');
    expect(
      container.read(playbackProvider).position,
      const Duration(seconds: 20),
    );
    expect(find.byType(SnackBar), findsNothing);
    // Class C is chosen now: l1 (class A, same teacher) stays unmarked.
    expect(hintOf(tester, 'l1'), isNull);
    expect(hintOf(tester, 'l3'), 'Your teacher has no class on this line');
  });

  testWidgets('a class of another teacher chosen: lines its teacher reads '
      'stay with them, unmarked', (tester) async {
    // Teacher 0 (the default) reads l1 and l2; Teacher 7 reads l2 and l3.
    final container = await _pump(
      tester,
      alignments: ChapterAlignments(
        chapter: 'chapter_01',
        lectures: [_lecture('A', '0'), _lecture('B', '7')],
        lines: [
          ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 10, 20)]),
          ChapterAlignmentsLine(
            lineId: 'l2',
            refs: [_ref(0, 20, 30), _ref(1, 5, 9)],
          ),
          ChapterAlignmentsLine(lineId: 'l3', refs: [_ref(1, 30, 40)]),
        ],
      ),
    );
    await tester.ensureVisible(playButtonOf('l3'));
    await tester.tap(playButtonOf('l3'));
    await tester.pump();
    await tester.pump();
    expect(container.read(playbackProvider).currentLecture?.id, 'B');
    // Teacher 7's class B is chosen: l2, which they read too, is theirs.
    expect(hintOf(tester, 'l2'), isNull);
    expect(hintOf(tester, 'l1'), 'Your teacher has no class on this line');
    await tester.ensureVisible(playButtonOf('l2'));
    await tester.tap(playButtonOf('l2'));
    await tester.pump();
    await tester.pump();
    expect(container.read(playbackProvider).currentLecture?.id, 'B');
    expect(
      container.read(playbackProvider).position,
      const Duration(seconds: 5),
    );
  });

  testWidgets('a teacher with no class chosen: lines they have no class on '
      'are marked', (tester) async {
    final container = await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('reader-teacher')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<ChapterSeries>, 'Teacher 7'),
    );
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).currentLecture, isNull);
    expect(find.text('Any class'), findsOneWidget);
    expect(hintOf(tester, 'l1'), 'Your teacher has no class on this line');
    expect(hintOf(tester, 'l3'), isNull);
    // l3 is Teacher 7's: it plays them, with no note.
    await tester.ensureVisible(playButtonOf('l3'));
    await tester.tap(playButtonOf('l3'));
    await tester.pump();
    await tester.pump();
    expect(container.read(playbackProvider).currentLecture?.id, 'B');
    expect(find.byType(SnackBar), findsNothing);
    // Class B is chosen now: the marks follow it.
    expect(hintOf(tester, 'l1'), 'Your teacher has no class on this line');
  });

  testWidgets('picking another teacher loads their first class', (
    tester,
  ) async {
    final container = await _pump(tester);
    await tester.tap(playButtonOf('l1'));
    await tester.pump();
    await tester.pump();
    expect(container.read(playbackProvider).currentLecture?.id, 'A');
    await tester.tap(find.byKey(const ValueKey('reader-teacher')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<ChapterSeries>, 'Teacher 7'),
    );
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).currentLecture?.id, 'B');
    expect(find.text('Part B'), findsOneWidget); // the class picker
    expect(hintOf(tester, 'l3'), isNull);
    expect(hintOf(tester, 'l1'), 'Your teacher has no class on this line');
  });

  testWidgets('choosing a class switches the player and the marks', (
    tester,
  ) async {
    final container = await _pump(tester);
    // Teacher 7's classes are offered once Teacher 7 is the teacher.
    await tester.tap(find.byKey(const ValueKey('reader-teacher')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<ChapterSeries>, 'Teacher 7'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reader-class')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reader-class-B')));
    await tester.pumpAndSettle();
    expect(find.byType(ClassSheet), findsNothing); // closed on choosing
    expect(container.read(playbackProvider).currentLecture?.id, 'B');
    expect(hintOf(tester, 'l3'), isNull);
    expect(hintOf(tester, 'l1'), 'Your teacher has no class on this line');
  });

  testWidgets('choosing a class scrolls the text to it', (tester) async {
    // Teacher 0 reads l1 in class A and l28, far down, in class C.
    final container = await _pump(
      tester,
      alignments: ChapterAlignments(
        chapter: 'chapter_01',
        lectures: [_lecture('A', '0'), _lecture('C', '0')],
        lines: [
          ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 10, 20)]),
          ChapterAlignmentsLine(lineId: 'l28', refs: [_ref(1, 30, 40)]),
        ],
      ),
    );
    expect(_lineText(_name(28)).hitTestable(), findsNothing);
    await tester.tap(find.byKey(const ValueKey('reader-class')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reader-class-C')));
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).currentLecture?.id, 'C');
    expect(_lineText(_name(28)).hitTestable(), findsOneWidget);
  });

  testWidgets('choosing a class scrolls to where it resumes', (tester) async {
    // Class C reads l2 first, then l28; it was left at 35 s, on l28.
    final userState = FakeUserStateDataSource();
    userState.positions['C'] = PlaybackPositionItem(
      lectureId: 'C',
      position: const Duration(seconds: 35),
      duration: const Duration(seconds: 1000),
      updatedAt: DateTime(2026),
    );
    final container = await _pump(
      tester,
      userState: userState,
      alignments: ChapterAlignments(
        chapter: 'chapter_01',
        lectures: [_lecture('A', '0'), _lecture('C', '0')],
        lines: [
          ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 10, 20)]),
          ChapterAlignmentsLine(lineId: 'l2', refs: [_ref(1, 10, 20)]),
          ChapterAlignmentsLine(lineId: 'l28', refs: [_ref(1, 30, 40)]),
        ],
      ),
    );
    expect(_lineText(_name(28)).hitTestable(), findsNothing);
    await tester.tap(find.byKey(const ValueKey('reader-class')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reader-class-C')));
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).currentLecture?.id, 'C');
    expect(_lineText(_name(28)).hitTestable(), findsOneWidget);
  });

  testWidgets('choosing a class with follow along off does not scroll', (
    tester,
  ) async {
    final container = await _pump(
      tester,
      alignments: ChapterAlignments(
        chapter: 'chapter_01',
        lectures: [_lecture('A', '0'), _lecture('C', '0')],
        lines: [
          ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 10, 20)]),
          ChapterAlignmentsLine(lineId: 'l28', refs: [_ref(1, 30, 40)]),
        ],
      ),
    );
    await container.read(textSettingsProvider.notifier).setFollowAlong(false);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reader-class')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reader-class-C')));
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).currentLecture?.id, 'C');
    expect(_lineText(_name(28)).hitTestable(), findsNothing);
  });

  /// Teacher 0: class A reads l1; class C reads l2 (10-20 s), l20 (20-30 s)
  /// and l28 (30-40 s). Teacher 7: class B reads l28 (5-9 s).
  final twoOfOneTeacher = ChapterAlignments(
    chapter: 'chapter_01',
    lectures: [_lecture('A', '0'), _lecture('C', '0'), _lecture('B', '7')],
    lines: [
      ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 10, 20)]),
      ChapterAlignmentsLine(lineId: 'l2', refs: [_ref(1, 10, 20)]),
      ChapterAlignmentsLine(lineId: 'l20', refs: [_ref(1, 20, 30)]),
      ChapterAlignmentsLine(
        lineId: 'l28',
        refs: [_ref(1, 30, 40), _ref(2, 5, 9)],
      ),
    ],
  );

  FakeUserStateDataSource savedAt(String id, int seconds) =>
      FakeUserStateDataSource(savedDuration: const Duration(seconds: 1000))
        ..savePosition(id, Duration(seconds: seconds));

  double scrollOffset(WidgetTester tester) => tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byType(SingleChildScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position
      .pixels;

  Future<void> chooseInPicker(WidgetTester tester, String id) async {
    await tester.tap(find.byKey(const ValueKey('reader-class')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('reader-class-$id')));
    await tester.pumpAndSettle();
  }

  testWidgets('a class chosen near its end, paused, right after a hand '
      'scroll: the text goes to its first line', (tester) async {
    final container = await _pump(
      tester,
      alignments: twoOfOneTeacher,
      userState: savedAt('C', 999), // within 2 s of the end: starts over
    );
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -5000),
    );
    await tester.pumpAndSettle();
    expect(_lineText(_name(2)).hitTestable(), findsNothing);
    await chooseInPicker(tester, 'C');
    expect(container.read(playbackProvider).currentLecture?.id, 'C');
    expect(container.read(playbackProvider).isPlaying, isFalse);
    expect(_lineText(_name(2)).hitTestable(), findsOneWidget);
  });

  testWidgets('a chosen class is revealed once: its saved position moving '
      'later does not scroll again', (tester) async {
    final userState = savedAt('C', 35);
    await _pump(tester, alignments: twoOfOneTeacher, userState: userState);
    await chooseInPicker(tester, 'C');
    expect(_lineText(_name(28)).hitTestable(), findsOneWidget);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, 5000),
    );
    await tester.pumpAndSettle();
    final top = scrollOffset(tester);
    await userState.savePlaybackPosition(
      'C',
      const Duration(seconds: 25),
      duration: const Duration(seconds: 1000),
    );
    await tester.pumpAndSettle();
    expect(scrollOffset(tester), top);
  });

  testWidgets('picking another teacher loads their class and goes to it', (
    tester,
  ) async {
    final container = await _pump(tester, alignments: twoOfOneTeacher);
    await tester.tap(playButtonOf('l1'));
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).currentLecture?.id, 'A');
    expect(_lineText(_name(28)).hitTestable(), findsNothing);
    await tester.tap(find.byKey(const ValueKey('reader-teacher')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<ChapterSeries>, 'Teacher 7'),
    );
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).currentLecture?.id, 'B');
    expect(_lineText(_name(28)).hitTestable(), findsOneWidget);
  });

  testWidgets('a line tapped while a chosen class is looked up: the tap '
      'stands and the text does not go to the chosen class', (tester) async {
    final content = _Content()..gates['C'] = Completer<void>();
    final container = await _pump(
      tester,
      alignments: twoOfOneTeacher,
      userState: savedAt('C', 35), // l28, off screen
      content: content,
    );
    await tester.tap(find.byKey(const ValueKey('reader-class')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reader-class-C')));
    await tester.pumpAndSettle();
    await tester.tap(playButtonOf('l1'));
    await tester.pumpAndSettle();
    content.gates['C']!.complete();
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).currentLecture?.id, 'A');
    expect(_lineText(_name(28)).hitTestable(), findsNothing);
  });

  testWidgets('a class not in the catalog: said so, nothing loads', (
    tester,
  ) async {
    final container = await _pump(
      tester,
      alignments: twoOfOneTeacher,
      missing: {'C'},
    );
    await tester.tap(find.byKey(const ValueKey('reader-class')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reader-class-C')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(container.read(playbackProvider).currentLecture, isNull);
    expect(find.text('That class is not available right now.'), findsOneWidget);
    // A line of it, tapped: the same.
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(playButtonOf('l2'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(container.read(playbackProvider).currentLecture, isNull);
    expect(find.text('That class is not available right now.'), findsOneWidget);
  });

  testWidgets('a saved teacher with no classes on the chapter: the note names '
      'the teacher that plays', (tester) async {
    final container = await _pump(tester);
    await container.read(textSettingsProvider.notifier).setPreferredSeries('9');
    await tester.pumpAndSettle();
    await tester.tap(playButtonOf('l1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(container.read(playbackProvider).currentLecture?.id, 'A');
    expect(
      find.text(
        'Your teacher has no classes on this chapter; playing '
        'Teacher 0.',
      ),
      findsOneWidget,
    );
  });

  group('follow along', () {
    /// Class A reads l1, then l28 (30-32 s) and l29 (32-40 s), far down.
    final farLines = ChapterAlignments(
      chapter: 'chapter_01',
      lectures: [_lecture('A', '0')],
      lines: [
        ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 10, 20)]),
        ChapterAlignmentsLine(lineId: 'l28', refs: [_ref(0, 30, 32)]),
        ChapterAlignmentsLine(lineId: 'l29', refs: [_ref(0, 32, 40)]),
      ],
    );

    _FakePlayback player(ProviderContainer c) =>
        c.read(playbackProvider.notifier) as _FakePlayback;

    testWidgets('waits after the reader scrolls, then follows again', (
      tester,
    ) async {
      final container = await _pump(tester, alignments: farLines);
      await tester.tap(playButtonOf('l1'));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();
      expect(scrollOffset(tester), greaterThan(0));
      player(container).at(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      expect(_isCurrent(tester, 'l28'), isTrue);
      expect(_lineText(_name(28)).hitTestable(), findsNothing);
      await tester.pump(const Duration(seconds: 5));
      player(container).at(const Duration(seconds: 33));
      await tester.pumpAndSettle();
      expect(_lineText(_name(29)).hitTestable(), findsOneWidget);
    });

    testWidgets('waits while the class loads, then catches up', (tester) async {
      final container = await _pump(tester, alignments: farLines);
      await tester.tap(playButtonOf('l1'));
      await tester.pumpAndSettle();
      player(container).loading(true);
      player(container).at(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      expect(_isCurrent(tester, 'l28'), isTrue);
      expect(_lineText(_name(28)).hitTestable(), findsNothing);
      player(container).loading(false);
      await tester.pumpAndSettle();
      expect(_lineText(_name(28)).hitTestable(), findsOneWidget);
    });

    testWidgets('highlights but does not scroll while paused', (tester) async {
      final container = await _pump(tester, alignments: farLines);
      await tester.tap(playButtonOf('l1'));
      await tester.pumpAndSettle();
      player(container).pauseNow();
      player(container).at(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      expect(_isCurrent(tester, 'l28'), isTrue);
      expect(_lineText(_name(28)).hitTestable(), findsNothing);
    });

    testWidgets('a class started elsewhere: opening its chapter goes to its '
        'line', (tester) async {
      await _pump(
        tester,
        alignments: farLines,
        playing: ('A', const Duration(seconds: 33)),
      );
      expect(_isCurrent(tester, 'l29'), isTrue);
      expect(_lineText(_name(29)).hitTestable(), findsOneWidget);
    });

    testWidgets('a class in its intro: its chapter opens at its first line, '
        'highlighted', (tester) async {
      // Class A's first line here, l28, comes 30 s in; it plays at 5 s.
      final intro = ChapterAlignments(
        chapter: 'chapter_01',
        lectures: [_lecture('A', '0')],
        lines: [
          ChapterAlignmentsLine(lineId: 'l28', refs: [_ref(0, 30, 40)]),
        ],
      );
      // As the Listening card and the mini player open it (placeOfPlaying).
      final container = await _pump(
        tester,
        alignments: intro,
        playing: ('A', const Duration(seconds: 5)),
      );
      final place = await container.read(textPlaybackProvider).placeOfPlaying();
      expect(place, const ReadingPlace('chapter_01', 'l28'));
      expect(_isCurrent(tester, 'l28'), isTrue);
      expect(_lineText(_name(28)).hitTestable(), findsOneWidget);
    });

    testWidgets('opened again at another line: catches up once the quiet '
        'window ends', (tester) async {
      final container = await _pump(
        tester,
        playing: ('A', const Duration(seconds: 33)),
        alignments: farLines,
      );
      expect(_lineText(_name(29)).hitTestable(), findsOneWidget);
      // A new ?line= on the open page (the route keeps the page).
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: const ChapterReaderPage(
                chapterKey: 'chapter_01',
                lineId: 'l2',
              ),
              bottomNavigationBar: const FromStartBar(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_lineText(_name(2)).hitTestable(), findsOneWidget);
      expect(_lineText(_name(29)).hitTestable(), findsNothing);
      // The span does not change; the quiet window alone brings it back.
      await tester.pump(const Duration(seconds: 4));
      expect(_lineText(_name(29)).hitTestable(), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(_lineText(_name(29)).hitTestable(), findsOneWidget);
    });

    testWidgets('a class started elsewhere is followed as it plays', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        playing: ('A', const Duration(seconds: 5)),
        alignments: farLines,
      );
      expect(scrollOffset(tester), 0);
      player(container).at(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      expect(_isCurrent(tester, 'l28'), isTrue);
      expect(_lineText(_name(28)).hitTestable(), findsOneWidget);
    });

    testWidgets('a long explanation between two lines keeps the last one '
        'read', (tester) async {
      final gap = ChapterAlignments(
        chapter: 'chapter_01',
        lectures: [_lecture('A', '0')],
        lines: [
          ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 10, 20)]),
          ChapterAlignmentsLine(lineId: 'l28', refs: [_ref(0, 30, 32)]),
          ChapterAlignmentsLine(lineId: 'l29', refs: [_ref(0, 600, 610)]),
        ],
      );
      final container = await _pump(tester, alignments: gap);
      await tester.tap(playButtonOf('l1'));
      await tester.pumpAndSettle();
      player(container).at(const Duration(seconds: 400));
      await tester.pumpAndSettle();
      expect(_isCurrent(tester, 'l28'), isTrue);
      expect(_lineText(_name(28)).hitTestable(), findsOneWidget);
    });

    testWidgets('after the reader scrolls away, catches up once the quiet '
        'window ends, without waiting for the next line', (tester) async {
      final container = await _pump(
        tester,
        playing: ('A', const Duration(seconds: 33)),
        alignments: farLines,
      );
      expect(_lineText(_name(29)).hitTestable(), findsOneWidget);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, 2000),
      );
      await tester.pumpAndSettle();
      expect(_lineText(_name(29)).hitTestable(), findsNothing);
      player(container).at(const Duration(seconds: 34)); // same line
      await tester.pump(const Duration(seconds: 4));
      expect(_lineText(_name(29)).hitTestable(), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(_lineText(_name(29)).hitTestable(), findsOneWidget);
    });

    testWidgets('a current line only partly in view is brought into view', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        playing: ('A', const Duration(seconds: 15)),
        alignments: farLines,
      );
      // Scroll so l28 only peeks above the foot of the view.
      final box = tester.getRect(_lineText(_name(28)));
      final view = tester.getRect(find.byType(SingleChildScrollView));
      await tester.drag(
        find.byType(SingleChildScrollView),
        Offset(0, -(box.top - view.bottom + box.height / 2)),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getRect(_lineText(_name(28))).bottom,
        greaterThan(view.bottom),
      );
      await tester.pump(const Duration(seconds: 5));
      player(container).at(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      final now = tester.getRect(_lineText(_name(28)));
      expect(now.top, greaterThanOrEqualTo(view.top));
      expect(now.bottom, lessThanOrEqualTo(view.bottom));
    });

    testWidgets('turned on while a class plays: goes to its line', (
      tester,
    ) async {
      final container = await _pump(tester, alignments: farLines);
      await container.read(textSettingsProvider.notifier).setFollowAlong(false);
      await tester.pumpAndSettle();
      await tester.tap(playButtonOf('l1'));
      await tester.pumpAndSettle();
      player(container).at(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      expect(_lineText(_name(28)).hitTestable(), findsNothing);
      await container.read(textSettingsProvider.notifier).setFollowAlong(true);
      await tester.pumpAndSettle();
      expect(_lineText(_name(28)).hitTestable(), findsOneWidget);
    });
  });

  group('downloads in the class list', () {
    // Queued downloads spin, so these pump for a while instead of settling.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Finder downloadButtonOf(String id) => find.descendant(
      of: find.byKey(ValueKey('reader-class-$id')),
      matching: find.byType(DownloadButton),
    );

    testWidgets('a class\'s download button downloads it, without choosing '
        'it', (tester) async {
      final downloads = FakeDownloadService();
      final container = await _pump(
        tester,
        alignments: _withIntros,
        downloads: downloads,
      );
      await tester.tap(find.byKey(const ValueKey('reader-class')));
      await tester.pumpAndSettle();
      await tester.tap(downloadButtonOf('B'));
      await settle(tester);
      expect(downloads.downloaded, ['B']);
      expect(container.read(playbackProvider).currentLecture, isNull);
      expect(find.byType(ClassSheet), findsOneWidget); // stays open
      expect(
        tester.widget<DownloadButton>(downloadButtonOf('B')).status,
        DownloadStatus.downloading,
      );

      downloads.finish('B');
      await settle(tester);
      expect(
        tester.widget<DownloadButton>(downloadButtonOf('B')).status,
        DownloadStatus.downloaded,
      );
    });

    testWidgets('the teacher\'s classes on the chapter download at once', (
      tester,
    ) async {
      final downloads = FakeDownloadService();
      await _pump(tester, alignments: _withIntros, downloads: downloads);
      await tester.tap(find.byKey(const ValueKey('reader-class')));
      await tester.pumpAndSettle();
      expect(find.text('All 2 classes on this chapter'), findsOneWidget);
      await tester.tap(find.text('Download all'));
      await settle(tester);
      expect(downloads.downloaded, ['A', 'B']);
      expect(find.text('Cancel'), findsOneWidget);

      downloads
        ..finish('A')
        ..finish('B');
      await settle(tester);
      expect(find.text('All 2 downloaded'), findsOneWidget);
    });

    testWidgets('no download-all for a teacher with one class here', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.byKey(const ValueKey('reader-class')));
      await tester.pumpAndSettle();
      expect(find.byType(ClassSheet), findsOneWidget);
      expect(find.byType(BulkDownloadBar), findsNothing);
      expect(downloadButtonOf('A'), findsOneWidget);
    });
  });

  testWidgets('a class\'s first line after an intro plays the line and '
      'offers the start; the offer goes once playback is past the line', (
    tester,
  ) async {
    final container = await _pump(tester, alignments: _withIntros);
    final fake = container.read(playbackProvider.notifier) as _FakePlayback;
    const label = 'From start of class (1:04 earlier)';
    await tester.tap(playButtonOf('l1'));
    await tester.pumpAndSettle();
    expect(
      container.read(playbackProvider).position,
      const Duration(seconds: 64),
    );
    expect(
      container.read(fromStartOfferProvider),
      const StartOffer(
        lectureId: 'A',
        start: Duration.zero,
        lineStart: Duration(seconds: 64),
        until: Duration(seconds: 74),
      ),
    );
    expect(find.text(label), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).position, Duration.zero);
    expect(find.text(label), findsNothing);

    // Offered again; gone once playback is 10 s past the line's start.
    await tester.tap(playButtonOf('l1'));
    await tester.pumpAndSettle();
    expect(find.text(label), findsOneWidget);
    fake.at(const Duration(seconds: 70));
    await tester.pumpAndSettle();
    expect(find.text(label), findsOneWidget);
    fake.at(const Duration(seconds: 75));
    await tester.pumpAndSettle();
    expect(find.text(label), findsNothing);

    // Offered again; the next tap takes it away (a later line of the class
    // offers nothing).
    await tester.tap(playButtonOf('l1'));
    await tester.pumpAndSettle();
    expect(find.text(label), findsOneWidget);
    await tester.tap(playButtonOf('l2'));
    await tester.pumpAndSettle();
    expect(
      container.read(playbackProvider).position,
      const Duration(seconds: 90),
    );
    expect(container.read(fromStartOfferProvider), isNull);
    expect(find.text(label), findsNothing);
  });

  testWidgets('a later chapter\'s part of a class offers its own start', (
    tester,
  ) async {
    final container = await _pump(
      tester,
      alignments: ChapterAlignments(
        chapter: 'chapter_01',
        lectures: [_lecture('A', '0').withStart(44)],
        lines: [
          ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 64, 70)]),
        ],
      ),
    );
    await tester.tap(playButtonOf('l1'));
    await tester.pumpAndSettle();
    expect(
      find.text('From start of this chapter in the class (0:20 earlier)'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(FromStartBar.buttonKey));
    await tester.pumpAndSettle();
    expect(
      container.read(playbackProvider).position,
      const Duration(seconds: 44),
    );
  });

  testWidgets('a short lead-in before a class\'s first line is played', (
    tester,
  ) async {
    final container = await _pump(tester, alignments: _withIntros);
    await tester.ensureVisible(playButtonOf('l3'));
    await tester.tap(playButtonOf('l3'));
    await tester.pumpAndSettle();
    final state = container.read(playbackProvider);
    expect(state.currentLecture?.id, 'B');
    expect(state.position, Duration.zero);
    expect(container.read(fromStartOfferProvider), isNull);
    expect(find.byKey(FromStartBar.buttonKey), findsNothing);
  });
}
