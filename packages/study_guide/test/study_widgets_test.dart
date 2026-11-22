import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_guide/study_guide.dart';
import 'package:text_shell/text_shell.dart';

import 'fixtures.dart';

// The guide's pure widgets: block treatments, the split, the pane's own
// behaviour (following far, the continue bar, the pinned section) and the
// colours.

Widget _app(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme,
  home: Scaffold(body: child),
);

StudyBlock _blockOf(
  BlockKind kind, {
  String text = 'The *tzimtzum* is **not** a hole.',
  String? title,
  String? question,
  AskedBy? askedBy,
  bool join = false,
}) => StudyBlock(
  kind: kind,
  text: InlineText(text),
  title: title,
  question: question == null ? null : InlineText(question),
  askedBy: askedBy,
  join: join,
  audio: [const BlockAudio(lecture: '059 x.mp3', start: 134, end: 160)],
);

Semantics _semanticsOf(WidgetTester tester, int index) => tester.widget(
  find.byWidgetPredicate(
    (w) => w is Semantics && w.properties.identifier == 'study-block-$index',
  ),
);

/// [blocks] blocks in sections of ten, each said one after another for
/// 60 s (a guide as long as chapter 10's).
StudyChapter _longGuide(int blocks) => StudyChapter(
  series: 's',
  chapter: 'chapter_10',
  title: 'Long',
  sections: [
    for (var s = 0; s < blocks / 10; s++)
      StudySection(
        title: 'Section $s',
        summary: InlineText('Summary $s'),
        passages: [
          StudyPassage(
            lines: ['line$s'],
            phrases: [
              StudyPhrase(
                he: 'שורה',
                en: InlineText('A line'),
                lines: ['line$s'],
              ),
            ],
            blocks: [
              for (var b = s * 10; b < s * 10 + 10 && b < blocks; b++)
                StudyBlock(
                  kind: BlockKind.explanation,
                  // Blocks of different lengths, as in the real guides.
                  text: InlineText('Block $b. ${'word ' * (10 + b * 7 % 90)}'),
                  audio: [
                    BlockAudio(
                      lecture: 'L',
                      start: b * 60.0,
                      end: b * 60.0 + 59,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
  ],
);

Widget _pane({
  required StudyChapter guide,
  int? currentBlock,
  ChapterLink? continuesIn,
  ValueChanged<String>? onOpen,
  void Function(String, double)? onPlay,
  Listenable? plays,
  String? playing,
}) => StudyGuidePane(
  guide: guide,
  current: ValueNotifier(const {}),
  plays: plays ?? ValueNotifier(0),
  progress: ValueNotifier(0.5),
  onPlay: onPlay ?? (_, _) {},
  onReveal: (_) {},
  onOpenChapter: onOpen ?? (_) {},
  currentBlock: currentBlock,
  continuesIn: continuesIn,
  playing: playing,
);

void main() {
  group('blocks', () {
    Future<void> pumpBlock(
      WidgetTester tester,
      StudyBlock block, {
      bool isCurrent = false,
      BlockPlay? play,
      bool collapsed = false,
      VoidCallback? onToggle,
    }) => tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: BlockView(
            block: block,
            index: 3,
            fontScale: 1,
            isCurrent: isCurrent,
            progress: ValueNotifier(0.25),
            play: play,
            collapsed: collapsed,
            onToggle: onToggle,
          ),
        ),
      ),
    );

    testWidgets('every kind renders, with its lead and title', (tester) async {
      final leads = {
        BlockKind.explanation: null,
        BlockKind.mashal: 'MASHAL · The film',
        BlockKind.story: 'STORY · The film',
        BlockKind.digression: 'DIGRESSION · The film',
        BlockKind.keyPoint: 'Key point:',
        BlockKind.avodah: 'In practice:',
        BlockKind.aside: 'ASIDE · The film',
        BlockKind.recap: 'RECAP · The film',
      };
      for (final MapEntry(key: kind, value: lead) in leads.entries) {
        await pumpBlock(tester, _blockOf(kind, title: 'The film'));
        expect(
          find.textContaining('is not a hole', findRichText: true),
          findsOneWidget,
          reason: '$kind',
        );
        if (lead != null) {
          expect(
            find.textContaining(lead, findRichText: true),
            findsOneWidget,
            reason: '$kind',
          );
        }
        final label = _semanticsOf(tester, 3).properties.label;
        expect(label, '${kindLabel(kind)}: The film');
      }
    });

    testWidgets('a question: who asked it, the question, then the answer', (
      tester,
    ) async {
      for (final (asked, lead) in [
        (AskedBy.student, 'Q (asked by a student): '),
        (AskedBy.teacher, 'Q (the teacher\'s question): '),
        (null, 'Q: '),
      ]) {
        await pumpBlock(
          tester,
          _blockOf(
            BlockKind.question,
            question: 'Is it a *hole*?',
            askedBy: asked,
            text: 'No.',
          ),
        );
        expect(
          find.text('${lead}Is it a hole?', findRichText: true),
          findsOneWidget,
        );
        expect(find.text('No.', findRichText: true), findsOneWidget);
      }
    });

    testWidgets('bold and italic from the Markdown', (tester) async {
      await pumpBlock(tester, _blockOf(BlockKind.explanation));
      final rich = tester.widget<RichText>(
        find.textContaining('is not a hole', findRichText: true),
      );
      final spans = <TextSpan>[];
      rich.text.visitChildren((s) {
        if (s is TextSpan && s.text != null) spans.add(s);
        return true;
      });
      expect(
        spans.firstWhere((s) => s.text == 'tzimtzum').style?.fontStyle,
        FontStyle.italic,
      );
      expect(
        spans.firstWhere((s) => s.text == 'not').style?.fontWeight,
        FontWeight.bold,
      );
    });

    testWidgets('a digression folds to its title and word count', (
      tester,
    ) async {
      var toggled = 0;
      final block = _blockOf(
        BlockKind.digression,
        title: 'Reb Hillel',
        text: 'one two three four',
      );
      await pumpBlock(tester, block, onToggle: () => toggled++);
      await tester.tap(find.byTooltip('Fold the digression'));
      expect(toggled, 1);
      await pumpBlock(tester, block, collapsed: true, onToggle: () {});
      expect(find.text('4 words'), findsOneWidget);
      expect(find.text('one two three four', findRichText: true), findsNothing);
      expect(find.byTooltip('Show the digression'), findsOneWidget);
    });

    testWidgets('the play button: its time, the class when another, replay '
        'when current; the rail only when current', (tester) async {
      var played = 0;
      await pumpBlock(
        tester,
        _blockOf(BlockKind.explanation),
        play: BlockPlay(start: 134.6, onPressed: () => played++),
      );
      expect(find.text('2:14'), findsOneWidget);
      expect(find.bySemanticsLabel('Play from 2:14'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is RailPainter,
        ),
        findsNothing,
      );
      await tester.tap(find.bySemanticsLabel('Play from 2:14'));
      expect(played, 1);

      await pumpBlock(
        tester,
        _blockOf(BlockKind.explanation),
        play: BlockPlay(start: 134, onPressed: () {}, otherClass: '059'),
      );
      expect(find.bySemanticsLabel('Play class 059 from 2:14'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_outlined), findsOneWidget);

      await pumpBlock(
        tester,
        _blockOf(BlockKind.explanation),
        isCurrent: true,
        play: BlockPlay(start: 134, onPressed: () {}),
      );
      expect(find.byIcon(Icons.replay), findsOneWidget);
      expect(_semanticsOf(tester, 3).properties.selected, isTrue);
      final rail = tester.widget<CustomPaint>(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is RailPainter,
        ),
      );
      expect((rail.painter! as RailPainter).filled, 0.25);
    });

    testWidgets('a block with no start has no play button', (tester) async {
      await pumpBlock(
        tester,
        StudyBlock(kind: BlockKind.explanation, text: _text),
      );
      expect(find.byType(InkWell), findsNothing);
    });

    test('clock times', () {
      expect(clockTime(0), '0:00');
      expect(clockTime(268.8), '4:28');
      expect(clockTime(3868), '1:04:28');
      expect(classShortName('059 Tape015-Side1-Ch9.mp3'), '059');
      expect(classShortName('Intro.mp3'), 'Intro.mp3');
    });
  });

  group('the split', () {
    test('which split for which body', () {
      expect(splitModeFor(const Size(400, 700)), SplitMode.stacked);
      expect(splitModeFor(const Size(800, 1100)), SplitMode.stacked);
      expect(splitModeFor(const Size(1100, 700)), SplitMode.sideBySide);
      // A landscape phone.
      expect(splitModeFor(const Size(800, 330)), SplitMode.sideBySide);
      expect(splitModeFor(const Size(500, 280)), SplitMode.guideOnly);
    });

    Widget split(SplitMode mode, {TextDirection dir = TextDirection.ltr}) =>
        _app(
          Directionality(
            textDirection: dir,
            child: SplitLayout(
              mode: mode,
              ratio: 0.4,
              text: const SizedBox.expand(key: ValueKey('text')),
              guide: const SizedBox.expand(key: ValueKey('guide')),
              onRatio: (_) {},
              onRatioEnd: () {},
              onReset: () {},
            ),
          ),
        );

    testWidgets('side by side, the text stays on the right in a '
        'right-to-left locale', (tester) async {
      await tester.pumpWidget(
        split(SplitMode.sideBySide, dir: TextDirection.rtl),
      );
      final text = tester.getRect(find.byKey(const ValueKey('text')));
      final guide = tester.getRect(find.byKey(const ValueKey('guide')));
      expect(guide.right, lessThan(text.left));
    });

    testWidgets('the guide alone keeps the text mounted, out of sight', (
      tester,
    ) async {
      await tester.pumpWidget(split(SplitMode.guideOnly));
      expect(find.byKey(const ValueKey('text')), findsNothing);
      expect(
        find.byKey(const ValueKey('text'), skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('guide')), findsOneWidget);
    });
  });

  group('the pane', () {
    testWidgets('following a far block of a long guide lands it 15% down', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final guide = _longGuide(136);
      for (final block in [120, 3, 77, 135]) {
        await tester.pumpWidget(_app(_pane(guide: guide, currentBlock: block)));
        await tester.pumpAndSettle();
        final list = tester.getRect(
          find.byKey(const ValueKey('study-guide-list')),
        );
        final top = tester
            .getTopLeft(
              find.byWidgetPredicate(
                (w) =>
                    w is Semantics &&
                    w.properties.identifier == 'study-block-$block',
              ),
            )
            .dy;
        // The item's top is at 15%; the block sits under its 14 px gap
        // (the last ones can't go up that far: the list ends).
        if (block < 130) {
          expect(
            top - list.top,
            closeTo(list.height * 0.15 + 14, 1.5),
            reason: '$block',
          );
        } else {
          expect(top, lessThan(list.bottom));
        }
      }
    });

    testWidgets('the continue bar opens the next chapter', (tester) async {
      String? opened;
      await tester.pumpWidget(
        _app(
          _pane(
            guide: chapter09(),
            continuesIn: (key: 'chapter_10', label: 'chapter 10'),
            onOpen: (k) => opened = k,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('The class continues in chapter 10'), findsOneWidget);
      await tester.tap(find.text('Open'));
      expect(opened, 'chapter_10');
    });

    testWidgets('the header: title, status, the overview folded', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_pane(guide: chapter09())));
      await tester.pumpAndSettle();
      expect(
        find.text('Draft, AI-drafted from the classes, not reviewed'),
        findsOneWidget,
      );
      expect(find.text('Chapter overview'), findsOneWidget);
      final overview = chapter09().overview!.paragraphs.first.first.text;
      expect(find.textContaining(overview, findRichText: true), findsNothing);
      await tester.tap(find.text('Chapter overview'));
      await tester.pumpAndSettle();
      expect(find.textContaining(overview, findRichText: true), findsOneWidget);
    });

    testWidgets('scrolled into a section, its title is pinned on top; '
        'tapping it folds the section', (tester) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final guide = _longGuide(40);
      await tester.pumpWidget(_app(_pane(guide: guide)));
      await tester.pumpAndSettle();
      expect(find.byType(SectionStrip), findsNothing);
      await tester.drag(
        find.byKey(const ValueKey('study-guide-list')),
        const Offset(0, -700),
      );
      await tester.pumpAndSettle();
      final strip = find.byType(SectionStrip);
      expect(strip, findsOneWidget);
      final title = tester.widget<SectionStrip>(strip).title;
      await tester.tap(strip);
      await tester.pumpAndSettle();
      final state = tester.state<StudyGuidePaneState>(
        find.byType(StudyGuidePane),
      );
      final s = int.parse(title.split(' ').last);
      expect(
        state.items.items.whereType<SectionTitleItem>().elementAt(s).collapsed,
        isTrue,
      );
    });

    testWidgets('a play resumes following (the reader\'s plays)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final plays = ValueNotifier(0);
      final guide = _longGuide(60);
      await tester.pumpWidget(
        _app(_pane(guide: guide, currentBlock: 30, plays: plays)),
      );
      await tester.pumpAndSettle();
      final state = tester.state<StudyGuidePaneState>(
        find.byType(StudyGuidePane),
      );
      await tester.drag(
        find.byKey(const ValueKey('study-guide-list')),
        const Offset(0, -1500),
      );
      await tester.pumpAndSettle();
      expect(state.isFollowPaused, isTrue);
      plays.value++;
      await tester.pumpAndSettle();
      expect(state.isFollowPaused, isFalse);
      expect(state.topOf(state.items.itemOfBlock(30)!), closeTo(0.15, 0.01));
    });
  });

  group('colours', () {
    double contrast(Color a, Color b) {
      final la = a.computeLuminance(), lb = b.computeLuminance();
      final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
      return (hi + 0.05) / (lo + 0.05);
    }

    for (final palette in TextShellPalette.values) {
      test('$palette: text on every tint, and leads in their ink, read at '
          '4.5:1', () {
        final theme = textShellTheme(palette);
        final scheme = theme.colorScheme;
        final c = StudyColors.forPalette(palette, scheme);
        for (final fill in [c.sageFill, c.slateFill, c.calloutFill]) {
          expect(contrast(scheme.onSurface, fill), greaterThan(4.5));
          expect(contrast(scheme.onSurfaceVariant, fill), greaterThan(4.5));
        }
        expect(contrast(c.sageInk, c.sageFill), greaterThan(4.5));
        expect(contrast(c.slateInk, c.slateFill), greaterThan(4.5));
        expect(contrast(c.lilacInk, scheme.surface), greaterThan(4.5));
        // Never amber: the tints are apart from the now-playing fill.
        final amber = theme.extension<ReaderColors>()!.followBar;
        for (final tint in [c.sageRule, c.slateRule, c.lilacRule]) {
          expect(
            HSVColor.fromColor(tint).hue - HSVColor.fromColor(amber).hue,
            isNot(inInclusiveRange(-30, 30)),
          );
        }
      });
    }

    testWidgets('picked by the palette the reader colours name', (
      tester,
    ) async {
      StudyColors? seen;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              seen = StudyColors.of(context);
              return const SizedBox();
            },
          ),
          theme: textShellTheme(TextShellPalette.paper),
        ),
      );
      final paper = textShellTheme(TextShellPalette.paper).colorScheme;
      expect(seen!.sageFill, StudyColors.paper(paper).sageFill);
      expect(seen!.sageFill, isNot(StudyColors.light().sageFill));
    });
  });

  test('the status line', () {
    expect(
      guideStatusLine(
        teacher: 'Rabbi Amiram Markel',
        status: 'draft',
        provenance: 'generated',
      ),
      'Rabbi Amiram Markel · Draft, AI-drafted from the classes, not reviewed',
    );
    expect(guideStatusLine(status: 'reviewed'), 'Reviewed');
    expect(incipitOf('א ב ג ד ה ו ז'), 'א ב ג ד ה…');
    expect(incipitOf('א ב'), 'א ב');
  });
}

final _text = InlineText('No audio.');
