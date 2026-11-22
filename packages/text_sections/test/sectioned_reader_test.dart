import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_sections/text_sections.dart';
import 'package:text_shell/text_shell_plugin.dart';
import 'package:text_shell/text_shell_testing.dart';

/// A digit-free name for line [i] (digits are stripped from line text).
String _name(int i) =>
    'שורה ${String.fromCharCode(0x05D0 + i % 22)}${i >= 22 ? 'ת' : ''}';

/// 30 one-line sections under a labelled one, so the text scrolls.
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
    for (final (i, id) in ['l1', 'l2', 'l25', 'l3'].indexed)
      ChapterAlignmentsLine(
        lineId: id,
        refs: [
          ChapterAlignmentsRef(
            lecture: 0,
            startSeconds: 10.0 * (i + 1),
            endSeconds: 10.0 * (i + 2),
            confidence: 1,
          ),
        ],
      ),
  ],
);

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  List<TextNode>? text,
  bool shown = true,
  SectionedTextLayout layout = const SectionedTextLayout(),
}) async {
  tester.view.physicalSize = const Size(420, 860);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = await readerTestContainer(
    text: text ?? _chapter,
    alignments: _alignments,
    layout: layout,
    prefs: {if (!shown) showSectionHeadings.key: false},
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(ReaderTestApp(container: container));
  await tester.pumpAndSettle();
  return container;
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
    expect(_drawn(tester), contains('1  הקדמה'));
    // The core's lines: play buttons on the aligned lines.
    expect(find.byType(LinePlayButton), findsNWidgets(4));
    expect(find.byType(ReaderLineView), findsNWidgets(30));
  });

  testWidgets('a book without labels still numbers its sections', (
    tester,
  ) async {
    await _pump(tester, text: _unlabelled);
    expect(find.text('1.2', findRichText: true), findsOneWidget);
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
      // After the size and the look.
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('appearance-dark'))).dy,
        lessThan(tester.getTopLeft(headings).dy),
      );
      await tester.tap(headings);
      await tester.pumpAndSettle();
      expect(container.read(showSectionHeadings.provider), isFalse);
      expect(_drawn(tester).where((t) => t.contains('הקדמה')), isEmpty);
      expect(_drawn(tester), isNot(contains('1')));
      // The sheet stays open, showing the new value.
      expect(tester.widget<SwitchListTile>(headings).value, isFalse);
      // Screen readers get the label once the sheet (which hides the page
      // from them while open) is closed.
      Navigator.of(tester.element(headings)).pop();
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp('הקדמה')), findsWidgets);
      // Shown again.
      await openOptions(tester);
      await tester.tap(headings);
      await tester.pumpAndSettle();
      expect(container.read(showSectionHeadings.provider), isTrue);
      expect(_drawn(tester), contains('1  הקדמה'));
      handle.dispose();
    });

    testWidgets('a saved choice applies when the chapter opens', (
      tester,
    ) async {
      await _pump(tester, shown: false);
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

    testWidgets('a book declared without labels offers no switch, even on a '
        'chapter that has some', (tester) async {
      await _pump(tester, layout: const SectionedTextLayout(hasLabels: false));
      await openOptions(tester);
      expect(headings, findsNothing);
    });

    testWidgets('hidden, the switch stays reachable to show them again', (
      tester,
    ) async {
      final container = await _pump(tester, text: _unlabelled, shown: false);
      await openOptions(tester);
      expect(headings, findsOneWidget);
      await tester.tap(headings);
      await tester.pumpAndSettle();
      expect(container.read(showSectionHeadings.provider), isTrue);
    });

    testWidgets('toggled while scrolled, the line at the top stays put', (
      tester,
    ) async {
      await _pump(tester);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
      // The topmost wholly visible line, and where it is.
      final view = tester.getRect(find.byType(SingleChildScrollView));
      final top = [for (var i = 2; i < 30; i++) _name(i)]
          .firstWhere((n) => tester.getRect(_lineText(n)).top >= view.top);
      final before = tester.getRect(_lineText(top)).top;
      await openOptions(tester);
      await tester.tap(headings);
      await tester.pumpAndSettle();
      expect(tester.getRect(_lineText(top)).top, closeTo(before, 1));
    });
  });
}
