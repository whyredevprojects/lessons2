import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';
import 'package:text_shell/text_shell_testing.dart';

// A feature the core knows nothing of, built only on the seam: a split view
// with a pane of its own under the text (as a study guide would be), turned
// on and off from the reading options, with its own data source.

final _split = TextPref<bool>('split.on', false);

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
                TextButton(
                  onPressed: () => scope.revealLine('l25'),
                  child: const Text('Show l25'),
                ),
                TextButton(
                  onPressed: () => scope.playLine('l1'),
                  child: const Text('Play l1'),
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

/// Class A reads l1, then l28 (30-32 s) and l29 (32-40 s), far down.
final _alignments = ChapterAlignments(
  chapter: 'chapter_01',
  lectures: const [
    ChapterAlignmentsLecture(
      id: 'A',
      url: 'u/A',
      title: 'Part A',
      seriesId: '0',
      series: 'Teacher 0',
      part: '',
      durationSeconds: 1000,
      alignment: '',
    ),
  ],
  lines: [
    ChapterAlignmentsLine(lineId: 'l1', refs: [_ref(10, 20)]),
    ChapterAlignmentsLine(lineId: 'l28', refs: [_ref(30, 32)]),
    ChapterAlignmentsLine(lineId: 'l29', refs: [_ref(32, 40)]),
  ],
);

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  bool split = false,
  double width = 420,
  TextLayout layout = const PlainTextLayout(),
  List<ReaderPlugin> plugins = const [_SplitPlugin()],
}) async {
  tester.view.physicalSize = Size(width, 860);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = await readerTestContainer(
    text: _chapter,
    alignments: _alignments,
    layout: layout,
    plugins: plugins,
    prefs: {if (split) _split.key: true},
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(ReaderTestApp(container: container));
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
      find.text(
        'Your teacher has no classes on this chapter; playing Teacher 0.',
      ),
      findsOneWidget,
    );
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
          title: 'T',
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
            title: 'T',
            plugins: const [_SplitPlugin(), _RowPlugin('a')],
          ),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(_guideText), 'the guide');
    });
  });
}
