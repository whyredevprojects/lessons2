import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';
import 'package:text_shell/text_shell_testing.dart';

import 'support/find_words.dart';

// A feature the core knows nothing of, built only on the seam: a split view
// with a pane of its own under the text (as a study guide would be), turned
// on and off from the reading options, with its own data source.

final _split = TextPref<bool>('split.on', false);

/// What the pane's last [ReaderScope.playAt] returned.
bool? _played;

/// The plugin's data source; the plugin overrides it with its own.
final _guideText = Provider<String>((ref) => 'no guide');

class _SplitPlugin extends ReaderPlugin {
  const _SplitPlugin();

  @override
  String get id => 'split';

  @override
  List<Override> get overrides => [_guideText.overrideWithValue('the guide')];

  @override
  List<TextPref<Object>> get prefs => [_split];

  @override
  List<ReadingOption> get readingOptions => const [
    _SplitOption(),
    _NeverOption(),
  ];

  @override
  Widget wrapBody(BuildContext context, ReaderScope scope, Widget text) =>
      _Split(scope: scope, text: text);
}

class _Split extends ConsumerWidget {
  const _Split({required this.scope, required this.text});

  final ReaderScope scope;
  final Widget text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(_split.provider)) return text;
    return LayoutBuilder(
      builder: (context, box) => Column(
        children: [
          SizedBox(height: box.maxHeight / 3, child: text),
          const Divider(height: 1),
          Expanded(
            key: const ValueKey('split-pane'),
            child: Column(
              children: [
                Text(ref.watch(_guideText)),
                ValueListenableBuilder(
                  valueListenable: scope.current,
                  builder: (_, current, _) =>
                      Text('following ${current.join(',')}'),
                ),
                ValueListenableBuilder(
                  valueListenable: scope.plays,
                  builder: (_, plays, _) => Text('plays $plays'),
                ),
                ValueListenableBuilder(
                  valueListenable: scope.taps,
                  builder: (_, tap, _) =>
                      Text('tapped ${tap?.lineId} #${identityHashCode(tap)}'),
                ),
                Text('opened at ${scope.openedAt}'),
                TextButton(
                  onPressed: () => scope.revealLine('l25'),
                  child: const Text('Show l25'),
                ),
                TextButton(
                  onPressed: () => scope.playLine('l1'),
                  child: const Text('Play l1'),
                ),
                TextButton(
                  onPressed: () async => _played = await scope.playAt(
                    'A',
                    const Duration(seconds: 31),
                  ),
                  child: const Text('Play A at 0:31'),
                ),
                TextButton(
                  onPressed: () async => _played = await scope.playAt(
                    'A',
                    const Duration(seconds: 31),
                    first: true,
                  ),
                  child: const Text('Play A first at 0:31'),
                ),
                TextButton(
                  onPressed: () async => _played = await scope.playAt(
                    'A',
                    const Duration(seconds: 8),
                    first: true,
                  ),
                  child: const Text('Play A first at 0:08'),
                ),
                TextButton(
                  onPressed: () async =>
                      _played = await scope.playAt('gone', Duration.zero),
                  child: const Text('Play gone'),
                ),
                TextButton(
                  onPressed: () => scope.note('a note'),
                  child: const Text('Note'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SplitOption extends ReadingOption {
  const _SplitOption();

  @override
  Widget? build(BuildContext context, WidgetRef ref, ReaderScope scope) =>
      SwitchListTile(
        key: const ValueKey('split-switch'),
        title: const Text('Split view'),
        value: ref.watch(_split.provider),
        onChanged: (on) =>
            scope.reflow(() => ref.read(_split.provider.notifier).set(on)),
      );
}

/// Never offered.
class _NeverOption extends ReadingOption {
  const _NeverOption();

  @override
  Widget? build(BuildContext context, WidgetRef ref, ReaderScope scope) => null;
}

/// A row tagged [tag].
class _Row extends ReadingOption {
  const _Row(this.tag);

  final String tag;

  @override
  Widget? build(BuildContext context, WidgetRef ref, ReaderScope scope) =>
      ListTile(key: ValueKey('row-$tag'), title: Text(tag));
}

class _RowPlugin extends ReaderPlugin {
  const _RowPlugin(this.id, {this.prefs = const []});

  @override
  final String id;

  @override
  final List<TextPref<Object>> prefs;

  @override
  List<ReadingOption> get readingOptions => [_Row(id)];
}

class _RowLayout extends PlainTextLayout {
  const _RowLayout();

  @override
  List<ReadingOption> get readingOptions => const [_Row('layout')];
}

/// A layout taking the full width (a commentary beside the text, say).
class _WideLayout extends PlainTextLayout {
  const _WideLayout();

  @override
  double? get maxTextWidth => null;
}

/// A digit-free name for line [i] (digits are stripped from line text).
String _name(int i) =>
    'שורה ${String.fromCharCode(0x05D0 + i % 22)}${i >= 22 ? 'ת' : ''}';

/// 30 lines, so the text scrolls.
final _chapter = <TextNode>[
  TextNode(
    children: [
      for (var i = 0; i < 30; i++)
        TextNode(
          children: [TextLine(id: 'l$i', text: _name(i))],
        ),
    ],
  ),
];

ChapterAlignmentsRef _ref(double start, double end) => ChapterAlignmentsRef(
  lecture: 0,
  startSeconds: start,
  endSeconds: end,
  confidence: 1,
);

/// Class A reads l1, then l28 (30-32 s) and l29 (32-40 s), far down; its
/// part on the chapter starts at [chapterStart] when given.
ChapterAlignments _alignmentsOf({double? chapterStart}) => ChapterAlignments(
  chapter: 'chapter_01',
  lectures: [
    ChapterAlignmentsLecture(
      id: 'A',
      url: 'u/A',
      title: 'Part A',
      seriesId: '0',
      series: 'Teacher 0',
      part: '',
      durationSeconds: 1000,
      alignment: '',
      chapterStartSeconds: chapterStart,
    ),
  ],
  lines: [
    ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(10, 20)]),
    ChapterAlignmentsLine(lineId: 'l28', refs: [_ref(30, 32)]),
    ChapterAlignmentsLine(lineId: 'l29', refs: [_ref(32, 40)]),
  ],
);

final _alignments = _alignmentsOf();

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  bool split = false,
  String? lineId,
  double width = 420,
  TextLayout layout = const PlainTextLayout(),
  List<ReaderPlugin> plugins = const [_SplitPlugin()],
  FakeContent? content,
  ChapterAlignments? alignments,
}) async {
  tester.view.physicalSize = Size(width, 860);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = await readerTestContainer(
    text: _chapter,
    alignments: alignments ?? _alignments,
    layout: layout,
    plugins: plugins,
    prefs: {if (split) _split.key: true},
    content: content,
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(ReaderTestApp(container: container, lineId: lineId));
  await tester.pumpAndSettle();
  return container;
}

final _textView = find.byType(SingleChildScrollView);

Finder _line(int i) => find.textContaining(
  RegExp('${RegExp.escape(_name(i))}\$'),
  findRichText: true,
);

/// Whether line [i] is wholly inside the text's scroll view.
bool _inView(WidgetTester tester, int i) {
  final view = tester.getRect(_textView);
  final line = tester.getRect(_line(i));
  return line.top >= view.top - 1 && line.bottom <= view.bottom + 1;
}

double _offset(WidgetTester tester) => tester
    .state<ScrollableState>(find.byType(Scrollable).first)
    .position
    .pixels;

/// Lets the reader's timers (quiet window, marks) run out.
Future<void> _drain(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpAndSettle();
}

Future<void> _openOptions(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Reading options'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a plugin wraps the body: the text above, its own pane below, '
      'with its own data', (tester) async {
    await _pump(tester, split: true);
    final view = tester.getRect(_textView);
    final pane = tester.getRect(find.byKey(const ValueKey('split-pane')));
    expect(view.bottom, lessThan(pane.top));
    expect(view.height, lessThan(pane.height));
    expect(find.text('the guide'), findsOneWidget);
    // The text is still the core's: its lines and play buttons.
    expect(find.byType(LinePlayButton), findsWidgets);
  });

  testWidgets('turned on from the reading options, the text keeps its '
      'scroll offset and its top line', (tester) async {
    await _pump(tester);
    await tester.drag(_textView, const Offset(0, -300));
    await tester.pumpAndSettle();
    final offset = _offset(tester);
    expect(offset, greaterThan(0));
    final view = tester.getRect(_textView);
    final top = [for (var i = 0; i < 30; i++) i]
        .firstWhere((i) => tester.getRect(_line(i)).top >= view.top);
    final before = tester.getRect(_line(top)).top;

    await _openOptions(tester);
    await tester.tap(find.byKey(const ValueKey('split-switch')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('split-pane')), findsOneWidget);
    expect(_offset(tester), offset);
    expect(tester.getRect(_line(top)).top, closeTo(before, 1));
  });

  testWidgets('follow along keeps the current line in view in the shorter '
      'text pane, and still waits after a scroll by hand', (tester) async {
    final container = await _pump(tester, split: true);
    final player =
        container.read(playbackProvider.notifier) as FakeReaderPlayback;
    await tester.tap(find.byType(LinePlayButton).first);
    await tester.pumpAndSettle();
    expect(find.text('following l1'), findsOneWidget);
    player.at(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(find.text('following l28'), findsOneWidget);
    expect(_inView(tester, 28), isTrue);

    await tester.drag(_textView, const Offset(0, 150));
    await tester.pumpAndSettle();
    expect(_inView(tester, 28), isFalse);
    player.at(const Duration(seconds: 33));
    await tester.pump(const Duration(seconds: 1));
    expect(_inView(tester, 29), isFalse);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(_inView(tester, 29), isTrue);
  });

  testWidgets('the plugin reveals a line in the text pane', (tester) async {
    await _pump(tester, split: true);
    expect(_inView(tester, 25), isFalse);
    await tester.tap(find.text('Show l25'));
    await tester.pumpAndSettle();
    expect(_inView(tester, 25), isTrue);
  });

  testWidgets('a reveal scrolls right after a scroll by hand, marks the '
      'line, and follow along waits before moving away', (tester) async {
    final container = await _pump(tester, split: true);
    final player =
        container.read(playbackProvider.notifier) as FakeReaderPlayback;
    await tester.tap(find.text('Play l1'));
    await tester.pumpAndSettle();
    // A scroll by hand starts the quiet window; the reveal ignores it.
    await tester.drag(_textView, const Offset(0, -40));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show l25'));
    await tester.pumpAndSettle();
    expect(_inView(tester, 25), isTrue);
    final view = tester.widget<ReaderLineView>(
      find.byWidgetPredicate((w) => w is ReaderLineView && w.line.id == 'l25'),
    );
    expect(view.marked.value, 'l25');
    // The class moves on: follow along waits, then catches up.
    player.at(const Duration(seconds: 31));
    await tester.pump(const Duration(seconds: 1));
    expect(_inView(tester, 28), isFalse);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(_inView(tester, 28), isTrue);
    expect(view.marked.value, isNull);
  });

  testWidgets('a reveal of a line not in the chapter does nothing', (
    tester,
  ) async {
    await _pump(tester, split: true);
    final before = _offset(tester);
    // Not a button in the pane: through the scope the pane was given.
    final scope = tester.widget<_Split>(find.byType(_Split)).scope;
    scope.revealLine('nope');
    await tester.pumpAndSettle();
    expect(_offset(tester), before);
  });

  testWidgets('the plugin plays a class from a moment: loaded there, the '
      'intro offer gone, the text showing where the class is', (tester) async {
    final container = await _pump(tester, split: true);
    container
        .read(fromStartOfferProvider.notifier)
        .show(
          const StartOffer(
            lectureId: 'A',
            start: Duration.zero,
            lineStart: Duration(seconds: 10),
            until: Duration(seconds: 20),
          ),
        );
    // Right after a scroll by hand: an explicit choice still scrolls.
    await tester.drag(_textView, const Offset(0, -40));
    await tester.pumpAndSettle();
    expect(_inView(tester, 28), isFalse);
    _played = null;
    await tester.tap(find.text('Play A at 0:31'));
    await tester.pumpAndSettle();
    expect(_played, isTrue);
    final state = container.read(playbackProvider);
    expect(state.currentLecture?.id, 'A');
    expect(state.position, const Duration(seconds: 31));
    expect(state.isPlaying, isTrue);
    expect(container.read(fromStartOfferProvider), isNull);
    expect(_inView(tester, 28), isTrue);

    // Already loaded: it seeks.
    container.read(playbackProvider.notifier).seek(Duration.zero);
    await tester.tap(find.text('Play A at 0:31'));
    await tester.pumpAndSettle();
    expect(
      container.read(playbackProvider).position,
      const Duration(seconds: 31),
    );
    // The quiet window from the scroll by hand runs out.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('played from the first of a class the plugin shows, the '
      'line\'s intro rule: a short lead-in played, a longer one offered', (
    tester,
  ) async {
    final container = await _pump(
      tester,
      split: true,
      alignments: _alignmentsOf(chapterStart: 0),
    );
    // 8 s into the class: under the snap, so from the class's start.
    _played = null;
    await tester.tap(find.text('Play A first at 0:08'));
    await tester.pumpAndSettle();
    expect(_played, isTrue);
    expect(container.read(playbackProvider).position, Duration.zero);
    expect(container.read(fromStartOfferProvider), isNull);

    // 31 s in: from there, with the class's start offered until its next
    // line, at least 45 s on.
    await tester.tap(find.text('Play A first at 0:31'));
    await tester.pumpAndSettle();
    expect(
      container.read(playbackProvider).position,
      const Duration(seconds: 31),
    );
    expect(
      container.read(fromStartOfferProvider),
      const StartOffer(
        lectureId: 'A',
        start: Duration.zero,
        lineStart: Duration(seconds: 31),
        until: Duration(seconds: 76),
      ),
    );

    // A plain play from a moment takes the offer away.
    await tester.tap(find.text('Play A at 0:31'));
    await tester.pumpAndSettle();
    expect(container.read(fromStartOfferProvider), isNull);
    await _drain(tester);
  });

  testWidgets('with follow along off, playing from a moment does not scroll', (
    tester,
  ) async {
    final container = await _pump(tester, split: true);
    await container.read(textSettingsProvider.notifier).setFollowAlong(false);
    await tester.pumpAndSettle();
    final before = _offset(tester);
    await tester.tap(find.text('Play A at 0:31'));
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).currentLecture?.id, 'A');
    expect(_offset(tester), before);
  });

  testWidgets('a class not in the catalog: false, with the reader\'s note', (
    tester,
  ) async {
    final container = await _pump(
      tester,
      split: true,
      content: FakeContent(missing: {'gone'}),
    );
    _played = null;
    await tester.tap(find.text('Play gone'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(_played, isFalse);
    expect(container.read(playbackProvider).currentLecture, isNull);
    expect(find.text('That class is not available right now.'), findsOne);
  });

  testWidgets('the plugin shows a note in the reader', (tester) async {
    await _pump(tester, split: true);
    await tester.tap(find.text('Note'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('a note'), findsOneWidget);
  });

  testWidgets('the plugin plays a line as a tap does, with its notes', (
    tester,
  ) async {
    final container = await _pump(tester, split: true);
    await container.read(textSettingsProvider.notifier).setPreferredSeries('9');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play l1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final state = container.read(playbackProvider);
    expect(state.currentLecture?.id, 'A');
    expect(state.position, const Duration(seconds: 10));
    expect(
      findWords(
        'Your teacher has no classes on this chapter; playing Teacher 0.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the plugin hears each play the reader asks for: a line, '
      'playLine, playAt, a class chosen', (tester) async {
    await _pump(tester, split: true);
    expect(find.text('plays 0'), findsOneWidget);
    expect(find.text('opened at null'), findsOneWidget);
    await tester.tap(find.byType(LinePlayButton).first);
    await tester.pumpAndSettle();
    expect(find.text('plays 1'), findsOneWidget);
    await tester.tap(find.text('Play l1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play A at 0:31'));
    await tester.pumpAndSettle();
    expect(find.text('plays 3'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('reader-class')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Part A').last);
    await tester.pumpAndSettle();
    expect(find.text('plays 4'), findsOneWidget);
  });

  testWidgets('the plugin hears each line tapped in the text, the same one '
      'again too; a tap plays nothing', (tester) async {
    await _pump(tester, split: true);
    expect(find.textContaining('tapped null'), findsOneWidget);
    final line = find.byWidgetPredicate(
      (w) => w is ReaderLineView && w.line.id == 'l2',
    );
    await tester.tap(line);
    await tester.pumpAndSettle();
    final first = find.textContaining('tapped l2 #');
    expect(first, findsOneWidget);
    final label = tester.widget<Text>(first).data;
    await tester.tap(line);
    await tester.pumpAndSettle();
    expect(find.textContaining('tapped l2 #'), findsOneWidget);
    expect(
      tester.widget<Text>(find.textContaining('tapped l2 #')).data,
      isNot(label),
    );
    expect(find.text('plays 0'), findsOneWidget);
  });

  testWidgets('the plugin knows the line the reader was opened at', (
    tester,
  ) async {
    await _pump(tester, split: true, lineId: 'l25');
    expect(find.text('opened at l25'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  group('what the text shows, aligning it and holding follow along', () {
    ReaderScope scopeOf(WidgetTester tester) =>
        tester.widget<_Split>(find.byType(_Split)).scope;

    /// Every view the scope publishes from now on.
    List<ReaderView> record(WidgetTester tester) {
      final views = <ReaderView>[];
      final scope = scopeOf(tester);
      void add() => views.add(scope.view.value);
      scope.view.addListener(add);
      addTearDown(() => scope.view.removeListener(add));
      // The first listener has what is in view measured at once.
      views.clear();
      return views;
    }

    /// Line [i]'s top as a share of the text's pane.
    double topShare(WidgetTester tester, int i) {
      final view = tester.getRect(_textView);
      return (tester.getRect(_line(i)).top - view.top) / view.height;
    }

    testWidgets('a drag reports the reader\'s own scroll, then its rest, '
        'with what is in view', (tester) async {
      await _pump(tester, split: true);
      final views = record(tester);
      await tester.drag(_textView, const Offset(0, -150));
      await tester.pumpAndSettle();
      expect(views.where((v) => !v.settled).map((v) => v.cause).toSet(), {
        ReaderScrollCause.user,
      });
      final last = views.last;
      expect(last.cause, ReaderScrollCause.user);
      expect(last.settled, isTrue);
      expect(last.order, [for (var i = 0; i < 30; i++) 'l$i']);
      expect(last.visible, isNotEmpty);
      expect(last.visible.keys.first, last.topLine);
      // The anchor: the first line at or below a quarter down.
      final anchor = int.parse(last.anchorLine!.substring(1));
      expect(topShare(tester, anchor), greaterThanOrEqualTo(0.249));
      expect(topShare(tester, anchor - 1), lessThan(0.25));
      final e = last.visible[last.anchorLine]!;
      expect(e.top, closeTo(topShare(tester, anchor), 0.01));
      await _drain(tester);
    });

    testWidgets('nothing is measured until something listens; the first '
        'listener gets what is in view at once', (tester) async {
      await _pump(tester, split: true);
      final scope = scopeOf(tester);
      final unlistened = scope.view.value;
      await tester.drag(_textView, const Offset(0, -150));
      await tester.pumpAndSettle();
      expect(scope.view.value, same(unlistened));
      void nothing() {}
      scope.view.addListener(nothing);
      addTearDown(() => scope.view.removeListener(nothing));
      expect(scope.view.value.cause, ReaderScrollCause.user);
      expect(scope.view.value.anchorLine, isNotNull);
      await _drain(tester);
    });

    testWidgets('a wheel scroll during follow along\'s move is the '
        'reader\'s: follow along waits out the quiet window', (tester) async {
      final container = await _pump(tester, split: true);
      final player =
          container.read(playbackProvider.notifier) as FakeReaderPlayback;
      final views = record(tester);
      await tester.tap(find.text('Play l1'));
      await tester.pumpAndSettle();
      player.at(const Duration(seconds: 31));
      // Follow along's move to l28 under way.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(views.last.cause, ReaderScrollCause.follow);
      tester.binding.handlePointerEvent(
        PointerScrollEvent(
          position: tester.getCenter(_textView),
          scrollDelta: const Offset(0, -2000),
        ),
      );
      await tester.pumpAndSettle();
      expect(views.last.cause, ReaderScrollCause.user);
      expect(_inView(tester, 28), isFalse);
      // The class moves on: follow along waits, then catches up.
      player.at(const Duration(seconds: 33));
      await tester.pump(const Duration(seconds: 1));
      expect(_inView(tester, 29), isFalse);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(_inView(tester, 29), isTrue);
    });

    testWidgets('follow along, a reveal and an open report their own '
        'causes', (tester) async {
      await _pump(tester, split: true, lineId: 'l20');
      expect(scopeOf(tester).view.value.cause, isNot(ReaderScrollCause.user));
      await _drain(tester);
      // Opened at once more, in the same chapter.
      final opened = record(tester);
      await tester.pumpWidget(
        ReaderTestApp(
          container: ProviderScope.containerOf(
            tester.element(find.byType(_Split)),
          ),
          lineId: 'l2',
        ),
      );
      await tester.pumpAndSettle();
      expect(opened.map((v) => v.cause), contains(ReaderScrollCause.open));
      expect(
        opened.map((v) => v.cause),
        isNot(contains(ReaderScrollCause.user)),
      );
      await _drain(tester);

      final views = record(tester);
      await tester.tap(find.text('Show l25'));
      await tester.pumpAndSettle();
      expect(views.map((v) => v.cause).toSet(), {ReaderScrollCause.reveal});
      await _drain(tester);

      views.clear();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(_Split)),
      );
      final player =
          container.read(playbackProvider.notifier) as FakeReaderPlayback;
      await tester.tap(find.text('Play l1'));
      await tester.pumpAndSettle();
      views.clear();
      player.at(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      expect(_inView(tester, 28), isTrue);
      expect(views, isNotEmpty);
      expect(views.map((v) => v.cause).toSet(), {ReaderScrollCause.follow});
      await _drain(tester);
    });

    testWidgets('alignLine puts the line at its alignment, unmarked, even '
        'when it is in view, and ignores a line not in the chapter', (
      tester,
    ) async {
      await _pump(tester, split: true);
      final scope = scopeOf(tester);
      expect(_inView(tester, 3), isTrue);
      final views = record(tester);
      scope.alignLine('l3', alignment: 0.25);
      await tester.pumpAndSettle();
      expect(topShare(tester, 3), closeTo(0.25, 0.01));
      expect(views.map((v) => v.cause).toSet(), {ReaderScrollCause.plugin});
      expect(views.last.anchorLine, 'l3');
      final view = tester.widget<ReaderLineView>(
        find.byWidgetPredicate((w) => w is ReaderLineView && w.line.id == 'l3'),
      );
      expect(view.marked.value, isNull);

      scope.alignLine('l12', alignment: 0.5, animate: false);
      await tester.pump();
      expect(topShare(tester, 12), closeTo(0.5, 0.01));

      final before = _offset(tester);
      scope.alignLine('nope', alignment: 0.25);
      await tester.pumpAndSettle();
      expect(_offset(tester), before);
    });

    testWidgets('alignLine leaves follow along free: no quiet window', (
      tester,
    ) async {
      final container = await _pump(tester, split: true);
      final player =
          container.read(playbackProvider.notifier) as FakeReaderPlayback;
      await tester.tap(find.text('Play l1'));
      await tester.pumpAndSettle();
      scopeOf(tester).alignLine('l15', alignment: 0.25);
      await tester.pumpAndSettle();
      player.at(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      expect(_inView(tester, 28), isTrue);
    });

    testWidgets('pauseFollow holds the text past the quiet window; a play '
        'lets go', (tester) async {
      final container = await _pump(tester, split: true);
      final player =
          container.read(playbackProvider.notifier) as FakeReaderPlayback;
      final scope = scopeOf(tester);
      await tester.tap(find.text('Play l1'));
      await tester.pumpAndSettle();
      scope.pauseFollow();
      expect(scope.followPaused.value, isTrue);
      player.at(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(_inView(tester, 28), isFalse);

      await tester.tap(find.text('Play l1'));
      await tester.pumpAndSettle();
      expect(scope.followPaused.value, isFalse);
      player.at(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      expect(_inView(tester, 28), isTrue);
    });

    testWidgets('pauseFollow is let go by scrolling the followed line back '
        'into view, and by resumeFollow', (tester) async {
      final container = await _pump(tester, split: true);
      final player =
          container.read(playbackProvider.notifier) as FakeReaderPlayback;
      final scope = scopeOf(tester);
      await tester.tap(find.text('Play l1'));
      await tester.pumpAndSettle();
      scope.pauseFollow();
      player.at(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      expect(_inView(tester, 28), isFalse);
      // Elsewhere: still held.
      await tester.drag(_textView, const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(scope.followPaused.value, isTrue);
      // To the end, where l28 is.
      await tester.drag(_textView, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(_inView(tester, 28), isTrue);
      expect(scope.followPaused.value, isFalse);
      await _drain(tester);

      scope.alignLine('l2', alignment: 0.25);
      await tester.pumpAndSettle();
      scope.pauseFollow();
      player.at(const Duration(seconds: 33));
      await tester.pumpAndSettle();
      expect(_inView(tester, 29), isFalse);
      scope.resumeFollow();
      await tester.pumpAndSettle();
      expect(scope.followPaused.value, isFalse);
      expect(_inView(tester, 29), isTrue);
    });
  });

  test('the shell\'s reader colours say which palette they are', () {
    for (final palette in TextShellPalette.values) {
      expect(
        textShellTheme(palette).extension<ReaderColors>()!.palette,
        palette,
      );
    }
    final light = textShellTheme(TextShellPalette.light);
    final dark = textShellTheme(TextShellPalette.dark);
    final l = light.extension<ReaderColors>()!;
    final d = dark.extension<ReaderColors>()!;
    expect(l.lerp(d, 0.4).palette, TextShellPalette.light);
    expect(l.lerp(d, 0.6).palette, TextShellPalette.dark);
    expect(l.copyWith(followBar: Colors.red).palette, TextShellPalette.light);
  });

  for (final (mode, width) in [('sheet', 420.0), ('popover', 1000.0)]) {
    testWidgets('option rows follow size and look: the layout\'s, then each '
        'plugin\'s in order, rows not offered left out ($mode)', (
      tester,
    ) async {
      await _pump(
        tester,
        width: width,
        layout: const _RowLayout(),
        plugins: const [_RowPlugin('a'), _SplitPlugin(), _RowPlugin('b')],
      );
      await _openOptions(tester);
      expect(
        find.byType(BottomSheet),
        mode == 'sheet' ? findsOne : findsNothing,
      );
      double top(Finder f) => tester.getTopLeft(f).dy;
      final order = [
        find.byTooltip('Larger text'),
        find.byKey(const ValueKey('appearance-dark')),
        find.byKey(const ValueKey('row-layout')),
        find.byKey(const ValueKey('row-a')),
        find.byKey(const ValueKey('split-switch')),
        find.byKey(const ValueKey('row-b')),
      ];
      for (final (i, f) in order.indexed.skip(1)) {
        expect(top(order[i - 1]), lessThan(top(f)), reason: '$f');
      }
      // The three tagged rows and the switch (a ListTile inside), nothing
      // for the option not offered.
      expect(find.byType(ListTile), findsNWidgets(4));
      expect(find.byType(SwitchListTile), findsOneWidget);
    });
  }

  testWidgets('the layout sets the text column\'s width', (tester) async {
    await _pump(tester, width: 1400, plugins: const []);
    expect(tester.getSize(_line(0)).width, lessThanOrEqualTo(760));
    await _pump(
      tester,
      width: 1400,
      layout: const _WideLayout(),
      plugins: const [],
    );
    expect(tester.getSize(_line(0)).width, greaterThan(1300));
  });

  group('textShellOverrides checks the extensions', () {
    final source = FakeTextSource(text: _chapter);
    List<Object> overrides(TextLayout layout, List<ReaderPlugin> plugins) =>
        textShellOverrides(
          source: source,
          title: (_) => 'T',
          layout: layout,
          plugins: plugins,
        );

    test('ids are unique', () {
      expect(
        () => overrides(const PlainTextLayout(), const [_RowPlugin('plain')]),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => overrides(const PlainTextLayout(), const [
          _RowPlugin('a'),
          _RowPlugin('a'),
        ]),
        throwsA(isA<AssertionError>()),
      );
    });

    test('preference keys are unique', () {
      expect(
        () => overrides(const PlainTextLayout(), [
          const _SplitPlugin(),
          _RowPlugin('b', prefs: [TextPref<bool>('split.on', true)]),
        ]),
        throwsA(isA<AssertionError>()),
      );
    });

    test('no preference takes a core setting\'s key', () {
      expect(
        () => overrides(const PlainTextLayout(), [
          _RowPlugin('a', prefs: [TextPref<double>('fontScale', 1)]),
        ]),
        throwsA(isA<AssertionError>()),
      );
    });

    test('distinct extensions pass, with their overrides', () {
      final container = ProviderContainer(
        overrides: [
          ...textShellOverrides(
            source: source,
            title: (_) => 'T',
            plugins: const [_SplitPlugin(), _RowPlugin('a')],
          ),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(_guideText), 'the guide');
    });
  });
}
