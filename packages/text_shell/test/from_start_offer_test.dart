import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell_plugin.dart';
import 'package:text_shell/text_shell.dart';
import 'package:ui/ui.dart';

import 'support/find_words.dart';

/// The "From start of class" offer in the real shell: up in the player area
/// right after the tap, with no player interaction (the audio never reports
/// that it is under way here, as just_audio's `play()` doesn't until a
/// pause), and taken away by the site's rules.

final _chapter = <TextNode>[
  TextNode(
    children: [
      for (var i = 1; i <= 4; i++)
        TextLine(id: 'l$i', text: 'שורה ${String.fromCharCode(0x05D0 + i)}'),
    ],
  ),
];

ChapterAlignmentsLecture _lecture(
  String id, {
  double chapterStart = 0,
  String series = '0',
}) => ChapterAlignmentsLecture(
  id: id,
  url: 'u/$id',
  title: 'Part $id',
  seriesId: series,
  series: series == '0' ? 'Teacher' : 'Teacher $series',
  part: '',
  durationSeconds: 1000,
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

/// Class A reads l1 after a 64 s intro, then l2; class B (another teacher)
/// reads only l3;
/// class C's part on the chapter starts at 40 s and reads l4 from 120 s.
final _alignments = ChapterAlignments(
  chapter: 'chapter_01',
  lectures: [
    _lecture('A'),
    _lecture('B', series: '7'),
    _lecture('C', chapterStart: 40),
  ],
  lines: [
    ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 64, 70)]),
    ChapterAlignmentsLine(lineId: 'l2', refs: [_ref(0, 90, 100)]),
    ChapterAlignmentsLine(lineId: 'l3', refs: [_ref(1, 300, 310)]),
    ChapterAlignmentsLine(lineId: 'l4', refs: [_ref(2, 120, 130)]),
  ],
);

class _Source implements TextSource {
  @override
  Future<List<String>> chapterKeys() async => ['chapter_01'];

  @override
  Future<Chapter> chapter(String key) async => _chapter;

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async => _alignments;
}

class _Content implements ContentDataSource {
  @override
  Future<Lecture> getLecture(String id) async => Lecture(
    id: id,
    title: 'Part $id',
    subtitle: 'Teacher',
    durationSeconds: 1000,
    representations: [
      MediaRepresentation(id: '${id}_a', url: 'u/$id', type: 'audio/mpeg'),
    ],
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A player whose load and play never complete (like just_audio's `play()`,
/// which completes only on a pause), but whose state follows at once.
class _HangingPlayback extends PlaybackNotifier {
  /// Makes [load] keep the previous class's position, as app_core's player
  /// does until the new source reports one (a stale, pre-seek position).
  bool staleLoad = false;

  @override
  PlaybackState build() => const PlaybackState();

  @override
  Future<void> restoreLast() async {}

  @override
  Future<void> load(
    Lecture lecture, {
    String? seriesId,
    Duration? startAt,
    bool startPlaying = true,
    bool inQueue = false,
  }) {
    state = PlaybackState(
      currentLecture: lecture,
      isPlaying: startPlaying,
      position: staleLoad ? state.position : startAt ?? Duration.zero,
      duration: const Duration(seconds: 1000),
    );
    return Completer<void>().future;
  }

  @override
  Future<void> seek(Duration position) async =>
      state = state.copyWith(position: position);

  @override
  Future<void> play() {
    state = state.copyWith(isPlaying: true);
    return Completer<void>().future;
  }

  void at(Duration position) => state = state.copyWith(position: position);

  /// What app_core's player does when playback fails (a load error, or the
  /// port's error stream): the class stays, with an error.
  void fail() => state = state.copyWith(
    isLoading: false,
    error: 'Playback failed. Please try again.',
  );
}

Future<(ProviderContainer, _HangingPlayback)> _pumpShell(
  WidgetTester tester,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final settings = MemoryTextSettingsStore();
  await settings.write(
    const TextSettings(lastRead: ReadingPlace('chapter_01')),
  );
  final container = ProviderContainer(
    overrides: [
      ...textShellOverrides(
        source: _Source(),
        settings: settings,
        title: (_) => 'T',
      ),
      userStateDataSourceProvider.overrideWithValue(FakeUserStateDataSource()),
      contentDataSourceProvider.overrideWithValue(_Content()),
      playbackProvider.overrideWith(_HangingPlayback.new),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: container.read(textRouterProvider),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (
    container,
    container.read(playbackProvider.notifier) as _HangingPlayback,
  );
}

Finder _playButtonOf(String id) => find.descendant(
  of: find.byWidgetPredicate((w) => w is ReaderLineView && w.line.id == id),
  matching: find.byType(LinePlayButton),
);

const _label = 'From start of class (1:04 earlier)';

/// Taps line [id]'s play button and lets the tap's work run, without
/// settling (the player's futures never complete).
Future<void> _tapLine(WidgetTester tester, String id) async {
  await tester.tap(_playButtonOf(id));
  await tester.pump();
  await tester.pump();
}

void main() {
  setUp(() => WidgetController.hitTestWarningShouldBeFatal = true);
  tearDown(() => WidgetController.hitTestWarningShouldBeFatal = false);

  testWidgets('the offer is in the player area right after the tap, and '
      'seeks the class to its start', (tester) async {
    final (container, _) = await _pumpShell(tester);
    expect(find.byKey(TestKeys.miniPlayer), findsNothing);

    await _tapLine(tester, 'l1');
    expect(find.byKey(TestKeys.miniPlayer), findsOneWidget);
    expect(find.text(_label), findsOneWidget);
    // Part of the player area, under the player's controls.
    final player = tester.getRect(find.byKey(TestKeys.miniPlayer));
    final pill = tester.getRect(find.byKey(FromStartBar.buttonKey));
    expect(pill.top, greaterThanOrEqualTo(player.bottom));
    expect(pill.height, lessThanOrEqualTo(40));
    expect(find.byType(SnackBar), findsNothing);

    await tester.tap(find.byKey(FromStartBar.buttonKey));
    await tester.pump();
    expect(container.read(playbackProvider).position, Duration.zero);
    expect(container.read(playbackProvider).currentLecture?.id, 'A');
    expect(find.text(_label), findsNothing);
  });

  testWidgets('the offer stands through the class\'s next line, at least '
      '45 s past the line, then goes', (tester) async {
    final (container, fake) = await _pumpShell(tester);
    await _tapLine(tester, 'l1');
    expect(find.text(_label), findsOneWidget);
    // A's next line (l2) is at 90 s, under the 45 s floor: until 109 s.
    expect(
      container.read(fromStartOfferProvider)?.until,
      const Duration(seconds: 109),
    );
    fake.at(const Duration(seconds: 64));
    await tester.pump();
    fake.at(const Duration(seconds: 95));
    await tester.pump();
    expect(find.text(_label), findsOneWidget);
    fake.at(const Duration(seconds: 109));
    await tester.pump();
    expect(find.text(_label), findsOneWidget);
    fake.at(const Duration(seconds: 110));
    await tester.pump();
    expect(find.text(_label), findsNothing);
    expect(container.read(fromStartOfferProvider), isNull);
  });

  testWidgets('the offer goes when another class is loaded, or on the next '
      'tap', (tester) async {
    final (container, fake) = await _pumpShell(tester);
    await _tapLine(tester, 'l1');
    expect(find.text(_label), findsOneWidget);
    await _tapLine(tester, 'l2');
    expect(container.read(playbackProvider).position.inSeconds, 90);
    expect(find.text(_label), findsNothing);

    await _tapLine(tester, 'l1');
    expect(find.text(_label), findsOneWidget);
    unawaited(
      fake.load(
        await container.read(contentDataSourceProvider).getLecture('B'),
      ),
    );
    await tester.pump();
    expect(find.text(_label), findsNothing);
    expect(container.read(fromStartOfferProvider), isNull);
  });

  testWidgets('the offer goes on a playback error', (tester) async {
    final (container, fake) = await _pumpShell(tester);
    await _tapLine(tester, 'l1');
    expect(find.text(_label), findsOneWidget);
    fake.fail();
    await tester.pump();
    expect(container.read(playbackProvider).currentLecture?.id, 'A');
    expect(find.text(_label), findsNothing);
    expect(container.read(fromStartOfferProvider), isNull);
  });

  testWidgets('the offer goes once playback is moved back before the '
      'offered start (more than 1 s)', (tester) async {
    final (container, fake) = await _pumpShell(tester);
    await _tapLine(tester, 'l4');
    const label = 'From start of this chapter in the class (1:20 earlier)';
    expect(find.text(label), findsOneWidget);
    final offer = container.read(fromStartOfferProvider)!;
    expect(offer.start, const Duration(seconds: 40));
    expect(offer.lineStart, const Duration(seconds: 120));
    // Back within the chapter's part, and up to 1 s before it: kept.
    fake.at(const Duration(seconds: 60));
    await tester.pump();
    fake.at(const Duration(milliseconds: 39500));
    await tester.pump();
    expect(find.text(label), findsOneWidget);
    // Scrubbed back further, into the previous chapter's part: gone.
    fake.at(const Duration(seconds: 38));
    await tester.pump();
    expect(find.text(label), findsNothing);
    expect(container.read(fromStartOfferProvider), isNull);
  });

  testWidgets('a stale position from before the seek to the line does not '
      'take the offer away; once the line is reached, the rules apply', (
    tester,
  ) async {
    final (container, fake) = await _pumpShell(tester);
    // Class B plays at 300 s; tapping l1 loads A, which still reports B's
    // position until its own source is under way.
    await _tapLine(tester, 'l3');
    fake.staleLoad = true;
    await _tapLine(tester, 'l1');
    expect(container.read(playbackProvider).currentLecture?.id, 'A');
    expect(container.read(playbackProvider).position.inSeconds, 300);
    expect(find.text(_label), findsOneWidget);
    // Further stale positions, past `until` (109 s), still don't count.
    fake.at(const Duration(seconds: 301));
    await tester.pump();
    expect(find.text(_label), findsOneWidget);
    // More than 2 s from the line is not the line yet either.
    fake.at(const Duration(seconds: 61));
    await tester.pump();
    expect(find.text(_label), findsOneWidget);
    // The seek lands on the line: armed. Then past `until`: gone.
    fake.at(const Duration(seconds: 64));
    await tester.pump();
    expect(find.text(_label), findsOneWidget);
    fake.at(const Duration(seconds: 110));
    await tester.pump();
    expect(find.text(_label), findsNothing);
    expect(container.read(fromStartOfferProvider), isNull);
  });

  test('the offer stands until the class\'s next line on the chapter, with '
      'a floor of 45 s past the line', () {
    ChapterAlignments data(List<ChapterAlignmentsLine> lines) =>
        ChapterAlignments(
          chapter: 'chapter_01',
          lectures: [_lecture('A'), _lecture('B')],
          lines: lines,
        );
    // The next line is well after the floor: until it starts.
    final far = data([
      ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 64, 70)]),
      // Another class's line in between doesn't count.
      ChapterAlignmentsLine(lineId: 'l2', refs: [_ref(1, 80, 90)]),
      ChapterAlignmentsLine(lineId: 'l3', refs: [_ref(0, 200, 210)]),
      ChapterAlignmentsLine(lineId: 'l4', refs: [_ref(0, 150, 160)]),
    ]);
    expect(
      startOfferUntil(far, far.lines.first.refs.first),
      const Duration(seconds: 150),
    );
    // The next line comes soon: the floor.
    final near = data([
      ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 64, 70)]),
      ChapterAlignmentsLine(lineId: 'l2', refs: [_ref(0, 72, 80)]),
    ]);
    expect(
      startOfferUntil(near, near.lines.first.refs.first),
      const Duration(seconds: 109),
    );
    // No next line: the line's end, or the floor.
    final last = data([
      ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 64, 200)]),
    ]);
    expect(
      startOfferUntil(last, last.lines.first.refs.first),
      const Duration(seconds: 200),
    );
    final short = data([
      ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(0, 64, 70)]),
    ]);
    expect(
      startOfferUntil(short, short.lines.first.refs.first),
      const Duration(seconds: 109),
    );
  });

  test('from a moment known to be the first of a class (a plugin\'s), '
      'the same rule without the text\'s lines', () {
    // A: part from 0, first line at 64 s; C: part from 40 s.
    expect(playStartAt(_alignments, 0, 10), (
      seekSeconds: 0.0,
      offerStartSeconds: null,
    ));
    expect(playStartAt(_alignments, 0, 30), (
      seekSeconds: 30.0,
      offerStartSeconds: 0.0,
    ));
    // Before the class's first line too: only the part's start counts.
    expect(playStartAt(_alignments, 2, 50), (
      seekSeconds: 40.0,
      offerStartSeconds: null,
    ));
    expect(playStartAt(_alignments, 2, 100), (
      seekSeconds: 100.0,
      offerStartSeconds: 40.0,
    ));
    // At or before the part's start: from there, nothing offered.
    expect(playStartAt(_alignments, 2, 40), (
      seekSeconds: 40.0,
      offerStartSeconds: null,
    ));
    // Until the class's next line after the moment, at least 45 s on.
    expect(startOfferUntilAt(_alignments, 0, 30), const Duration(seconds: 75));
    expect(startOfferUntilAt(_alignments, 0, 20), const Duration(seconds: 65));
    expect(startOfferUntilAt(_alignments, 0, 80), const Duration(seconds: 125));
    // Where the plugin's own start row says the class starts.
    expect(
      classStartAt(_alignments, 'C', const Duration(seconds: 100)),
      const ClassStart(
        lectureId: 'C',
        start: Duration(seconds: 40),
        earlier: Duration(seconds: 60),
      ),
    );
    expect(classStartAt(_alignments, 'C', const Duration(seconds: 50)), isNull);
    expect(classStartAt(_alignments, 'B', const Duration(seconds: 10)), isNull);
    expect(classStartAt(_alignments, 'X', const Duration(seconds: 90)), isNull);
  });

  testWidgets('a note and the offer both show, the note above the player', (
    tester,
  ) async {
    final (container, _) = await _pumpShell(tester);
    // Class B chosen (played from l3); its teacher has no class on l1, so
    // A, another teacher's, plays, noted.
    await _tapLine(tester, 'l3');
    expect(container.read(playbackProvider).currentLecture?.id, 'B');
    await _tapLine(tester, 'l1');
    await tester.pump(const Duration(milliseconds: 500)); // snack bar in
    expect(container.read(playbackProvider).currentLecture?.id, 'A');
    expect(
      findWords(
        'Your teacher has no class on this line; playing Teacher: '
        'Part A.',
      ),
      findsOneWidget,
    );
    expect(find.text(_label), findsOneWidget);
    final note = tester.getRect(find.byType(SnackBar));
    final player = tester.getRect(find.byKey(TestKeys.miniPlayer));
    expect(note.bottom, lessThanOrEqualTo(player.top));
    // The pill stays usable while the note shows.
    await tester.tap(find.byKey(FromStartBar.buttonKey));
    await tester.pump();
    expect(container.read(playbackProvider).position, Duration.zero);
    await tester.pump(const Duration(seconds: 5));
  });
}
