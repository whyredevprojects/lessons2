import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_guide/study_guide.dart';
import 'package:text_shell/text_shell.dart';
import 'package:ui/ui.dart' show TestKeys;

import 'fixtures.dart';

// The guide's pure widgets: block treatments, the split, the pane's own
// behaviour (following far, the continue bar, the pinned section) and the
// colours.

Widget _app(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme,
  home: Scaffold(body: child),
);

StudyGuideBlock _blockOf(
  StudyGuideBlockKind kind, {
  String text = 'The *tzimtzum* is **not** a hole.',
  String? title,
  String? question,
  StudyGuideBlockAskedBy? askedBy,
  bool join = false,
}) => StudyGuideBlock(
  kind: kind,
  text: text,
  title: title,
  question: question,
  askedBy: askedBy,
  join: join,
  audio: [const StudyGuideAudio(lecture: '059 x.mp3', start: 134, end: 160)],
);

Semantics _semanticsOf(WidgetTester tester, int index) => tester.widget(
  find.byWidgetPredicate(
    (w) => w is Semantics && w.properties.identifier == 'study-block-$index',
  ),
);

/// [blocks] blocks in sections of ten, each said one after another for
/// 60 s (a guide as long as chapter 10's). Unless [translated], its
/// phrases are Hebrew only (read without translating).
StudyGuide _longGuide(int blocks, {bool translated = true}) => StudyGuide(
  overview: '',
  status: StudyGuideStatus.draft,
  series: 's',
  chapter: 'chapter_10',
  title: 'Long',
  sections: [
    for (var s = 0; s < blocks / 10; s++)
      StudyGuideSection(
        title: 'Section $s',
        summary: 'Summary $s',
        passages: [
          StudyGuidePassage(
            lines: ['line$s'],
            phrases: [
              StudyGuidePhrase(
                he: 'שורה',
                en: translated ? 'A line' : null,
                lines: ['line$s'],
              ),
            ],
            blocks: [
              for (var b = s * 10; b < s * 10 + 10 && b < blocks; b++)
                StudyGuideBlock(
                  kind: StudyGuideBlockKind.explanation,
                  // Blocks of different lengths, as in the real guides.
                  text: 'Block $b. ${'word ' * (10 + b * 7 % 90)}',
                  audio: [
                    StudyGuideAudio(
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

/// Taps a contents row at its start: its middle may be its play button.
Future<void> _tapRow(WidgetTester tester, Finder row) => tester.tapAt(
  tester.getTopLeft(row) + Offset(24, tester.getSize(row).height / 2),
);

Widget _pane({
  required StudyGuide guide,
  int? currentBlock,
  ChapterLink? continuesIn,
  ValueChanged<String>? onOpen,
  void Function(String, double)? onPlay,
  Listenable? plays,
  String? playing,
  ValueNotifier<Set<String>>? current,
  VoidCallback? onFollowResumed,
}) => StudyGuidePane(
  guide: guide,
  current: current ?? ValueNotifier(const {}),
  plays: plays ?? ValueNotifier(0),
  progress: ValueNotifier(0.5),
  onPlay: (l, s, {asIs = false}) {
    onPlay?.call(l, s);
    return true;
  },
  onReveal: (_) {},
  onOpenChapter: onOpen ?? (_) {},
  currentBlock: currentBlock,
  continuesIn: continuesIn,
  playing: playing,
  onFollowResumed: onFollowResumed,
);

void main() {
  group('blocks', () {
    Future<void> pumpBlock(
      WidgetTester tester,
      StudyGuideBlock block, {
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
        StudyGuideBlockKind.explanation: null,
        StudyGuideBlockKind.mashal: 'MASHAL · The film',
        StudyGuideBlockKind.story: 'STORY · The film',
        StudyGuideBlockKind.digression: 'DIGRESSION · The film',
        StudyGuideBlockKind.keypoint: 'Key point:',
        StudyGuideBlockKind.avodah: 'In practice:',
        StudyGuideBlockKind.aside: 'ASIDE · The film',
        StudyGuideBlockKind.recap: 'RECAP · The film',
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
        expect(label, '${kindLabel(englishWords, kind)}: The film');
      }
    });

    testWidgets('a question: who asked it, the question, then the answer', (
      tester,
    ) async {
      for (final (asked, lead) in [
        (StudyGuideBlockAskedBy.student, 'Q (asked by a student): '),
        (StudyGuideBlockAskedBy.teacher, 'Q (the teacher\'s question): '),
        (null, 'Q: '),
      ]) {
        await pumpBlock(
          tester,
          _blockOf(
            StudyGuideBlockKind.question,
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
      await pumpBlock(tester, _blockOf(StudyGuideBlockKind.explanation));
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
        StudyGuideBlockKind.digression,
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
        _blockOf(StudyGuideBlockKind.explanation),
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
        _blockOf(StudyGuideBlockKind.explanation),
        play: BlockPlay(start: 134, onPressed: () {}, otherClass: '059'),
      );
      expect(find.bySemanticsLabel('Play class 059 from 2:14'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_outlined), findsOneWidget);

      await pumpBlock(
        tester,
        _blockOf(StudyGuideBlockKind.explanation),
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
        StudyGuideBlock(
          audio: const [],
          kind: StudyGuideBlockKind.explanation,
          text: _text,
        ),
      );
      expect(find.byType(InkWell), findsNothing);
    });

    test('a guide in Hebrew letters reads right to left', () {
      expect(guideTextDirection('דער בינוני'), TextDirection.rtl);
      expect(guideTextDirection('The beinoni'), TextDirection.ltr);
      // An English sentence that opens with a Hebrew word.
      expect(guideTextDirection('בינוני is his word'), TextDirection.ltr);
    });

    test('clock times', () {
      expect(clockTime(0), '0:00');
      expect(clockTime(268.8), '4:28');
      expect(clockTime(3868), '1:04:28');
      expect(classShortName('059 Tape015-Side1-Ch9.mp3'), '059');
      expect(classShortName('Intro.mp3'), 'Intro.mp3');
      expect(classShortName('Intro.mp3', ordinal: 2), '2');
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
      expect(find.text('AI draft, not reviewed'), findsOneWidget);
      expect(find.text('Chapter overview'), findsOneWidget);
      final overview = chapter09().overviewText.paragraphs.first.first.text;
      expect(find.textContaining(overview, findRichText: true), findsNothing);
      await tester.tap(find.text('Chapter overview'));
      await tester.pumpAndSettle();
      expect(find.textContaining(overview, findRichText: true), findsOneWidget);
    });

    testWidgets('scrolled into a section, its title is pinned on top; '
        'its fold button folds the section', (tester) async {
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
      await tester.tap(find.byTooltip('Fold section'));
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

    testWidgets('folded from deep in a long section, its title lands on '
        'top', (tester) async {
      tester.view.physicalSize = const Size(390, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(_pane(guide: _longGuide(40))));
      await tester.pumpAndSettle();
      final list = find.byKey(const ValueKey('study-guide-list'));
      for (var i = 0; i < 8; i++) {
        await tester.drag(list, const Offset(0, -300));
        await tester.pumpAndSettle();
      }
      final title = tester
          .widget<SectionStrip>(find.byType(SectionStrip))
          .title;
      await tester.tap(find.byTooltip('Fold section'));
      await tester.pumpAndSettle();
      final heading = find.text(title, findRichText: true);
      expect(heading, findsWidgets);
      final top = tester.getTopLeft(list).dy;
      expect(
        tester.getTopLeft(heading.first).dy - top,
        inInclusiveRange(0, 60),
      );
      expect(find.byType(SectionStrip), findsNothing);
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

  group('the pane, more', () {
    testWidgets('every resume of following is told: the chip, a play, '
        'another guide', (tester) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final plays = ValueNotifier(0);
      var resumed = 0;
      Widget pane(StudyGuide guide) => _app(
        _pane(
          guide: guide,
          currentBlock: 30,
          plays: plays,
          onFollowResumed: () => resumed++,
        ),
      );
      await tester.pumpWidget(pane(_longGuide(60)));
      await tester.pumpAndSettle();
      final state = tester.state<StudyGuidePaneState>(
        find.byType(StudyGuidePane),
      );
      final list = find.byKey(const ValueKey('study-guide-list'));
      Future<void> pause() async {
        await tester.drag(list, const Offset(0, -1500));
        await tester.pumpAndSettle();
        expect(state.isFollowPaused, isTrue);
      }

      await pause();
      final before = resumed;
      await tester.tap(find.byKey(TestKeys.nowPlayingChip));
      await tester.pumpAndSettle();
      expect(state.isFollowPaused, isFalse);
      expect(resumed, greaterThan(before));

      await pause();
      final beforePlay = resumed;
      plays.value++;
      await tester.pumpAndSettle();
      expect(resumed, greaterThan(beforePlay));

      await pause();
      final beforeSwap = resumed;
      await tester.pumpWidget(pane(_longGuide(50)));
      await tester.pumpAndSettle();
      expect(state.isFollowPaused, isFalse);
      expect(resumed, greaterThan(beforeSwap));
    });

    testWidgets('a phrase the class does not translate is its Hebrew '
        'alone, on a phone and in two columns', (tester) async {
      final phrases = [
        const StudyGuidePhrase(he: 'והתירוץ לכל זה', lines: ['a']),
        StudyGuidePhrase(
          he: 'הוא ענין הצמצום',
          en: 'it is the matter of the *tzimtzum*',
          lecture: 'L',
          start: 1,
          end: 2,
          lines: const ['a'],
        ),
      ];
      for (final two in [false, true]) {
        await tester.pumpWidget(
          _app(
            PhraseTable(
              phrases: phrases,
              current: ValueNotifier(const {}),
              fontScale: 1,
              expanded: true,
              onToggle: () {},
              twoColumns: two,
            ),
          ),
        );
        expect(find.text('והתירוץ לכל זה'), findsOneWidget);
        expect(find.text('הוא ענין הצמצום'), findsOneWidget);
        final row = find.byKey(const ValueKey('study-phrase-0'));
        expect(
          find.descendant(of: row, matching: find.byType(RichText)),
          findsOneWidget, // the Hebrew's, and no English
        );
        expect(
          find.textContaining('it is the matter of the', findRichText: true),
          findsOneWidget,
        );
      }
    });

    testWidgets('phrases\' Hebrew sits flush right on a phone as beside '
        'the English; a passage\'s dot is beside its incipit', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final guide = chapter09();
      final phrase = guide.sections[0].passages[0].phraseList[0];
      for (final two in [false, true]) {
        await tester.pumpWidget(
          _app(
            PhraseTable(
              phrases: [phrase],
              current: ValueNotifier(const {}),
              fontScale: 1,
              expanded: true,
              onToggle: () {},
              twoColumns: two,
            ),
          ),
        );
        final he = tester.widget<Text>(find.text(phrase.he));
        expect(he.textAlign, TextAlign.start);
        expect(
          Directionality.of(tester.element(find.text(phrase.he))),
          TextDirection.rtl,
        );
      }
      await tester.pumpWidget(
        _app(
          PassageHeader(
            lines: const ['a'],
            current: ValueNotifier(const {'a'}),
            fontScale: 1,
            incipit: 'והתירוץ לכל זה',
            onReveal: () {},
          ),
        ),
      );
      final dot = tester.getRect(
        find.byKey(const ValueKey('study-passage-dot')),
      );
      final text = tester.getRect(find.text('והתירוץ לכל זה'));
      final icon = tester.getRect(find.byIcon(Icons.arrow_outward));
      expect(dot.left, greaterThanOrEqualTo(text.right));
      expect(dot.right, lessThanOrEqualTo(icon.left));
    });

    testWidgets('handed a guide with fewer sections while a section is '
        'pinned: no stale strip', (tester) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Opened at a block of the third section.
      await tester.pumpWidget(
        _app(_pane(guide: _longGuide(60), currentBlock: 25)),
      );
      await tester.pumpAndSettle();
      final strip = find.byType(SectionStrip);
      expect(strip, findsOneWidget);
      expect(
        int.parse(tester.widget<SectionStrip>(strip).title.split(' ').last),
        greaterThan(0),
      );
      // One section: the old strip's index is past its end.
      final small = _longGuide(10);
      await tester.pumpWidget(_app(_pane(guide: small)));
      expect(tester.takeException(), isNull);
      for (final s in tester.widgetList<SectionStrip>(strip)) {
        expect(s.title, small.sections.first.title);
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('a wide pane centres a column of at most 680 px', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(_pane(guide: chapter09(), currentBlock: 0)));
      await tester.pumpAndSettle();
      final block = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.identifier == 'study-block-0',
        ),
      );
      final gutter = StudyGuidePaneState.scrollbarGutter;
      final side = (1200 - gutter - StudyGuidePaneState.maxContentWidth) / 2;
      expect(block.left, closeTo(side, 0.5));
      expect(block.right, closeTo(1200 - side - gutter, 0.5));
    });

    testWidgets('the line being read is translated above the current block '
        'while its passage\'s phrases are out of view', (tester) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final guide = _longGuide(60);
      final current = ValueNotifier<Set<String>>({'line3'});
      final echo = find.byKey(const ValueKey('study-now-reading'));
      // Block 38: far below its passage's phrases.
      await tester.pumpWidget(
        _app(_pane(guide: guide, currentBlock: 38, current: current)),
      );
      await tester.pumpAndSettle();
      expect(echo, findsOneWidget);
      final block = find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.identifier == 'study-block-38',
      );
      expect(find.descendant(of: block, matching: echo), findsOneWidget);
      // Highlighted with its line, and gone when no phrase is read.
      expect(
        find.descendant(of: echo, matching: find.text('A line')),
        findsOneWidget,
      );
      current.value = {'elsewhere'};
      await tester.pumpAndSettle();
      expect(echo, findsNothing);
      current.value = {'line3'};
      await tester.pumpAndSettle();
      expect(echo, findsOneWidget);

      // The guide at its top, then the class on block 0, in view under its
      // passage's phrases: the highlighted row is wholly in view there, so
      // the block needs none.
      current.value = {'line0'};
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(_pane(guide: guide, current: current)));
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _app(_pane(guide: guide, current: current, currentBlock: 0)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SectionStrip), findsNothing);
      expect(echo, findsNothing);
      final row = tester.getRect(find.text('A line'));
      final list = tester.getRect(
        find.byKey(const ValueKey('study-guide-list')),
      );
      expect(row.top, greaterThan(list.top));
      expect(row.bottom, lessThan(list.bottom));
    });

    testWidgets('a passage read without translating shows no translation, '
        'in its place or above the current block', (tester) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final guide = _longGuide(60, translated: false);
      final current = ValueNotifier<Set<String>>({'line0'});
      await tester.pumpWidget(_app(_pane(guide: guide, current: current)));
      await tester.pumpAndSettle();
      expect(find.text('Translation'), findsNothing);
      expect(find.text('שורה'), findsNothing);
      current.value = {'line3'};
      await tester.pumpWidget(
        _app(_pane(guide: guide, currentBlock: 38, current: current)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('study-now-reading')), findsNothing);
      expect(find.text('שורה'), findsNothing);
    });

    testWidgets('while following is paused, the translation above the block '
        'stays put', (tester) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final guide = _longGuide(60);
      final current = ValueNotifier<Set<String>>({'line3'});
      Widget pane(int block) =>
          _app(_pane(guide: guide, currentBlock: block, current: current));
      await tester.pumpWidget(pane(35));
      await tester.pumpAndSettle();
      final state = tester.state<StudyGuidePaneState>(
        find.byType(StudyGuidePane),
      );
      await tester.drag(
        find.byKey(const ValueKey('study-guide-list')),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      expect(state.isFollowPaused, isTrue);
      final place = state.firstInView;
      // The class moves on, and reads another line: nothing above the view
      // changes height, so the guide stays where the reader put it.
      current.value = {'line4'};
      await tester.pumpWidget(pane(45));
      await tester.pumpAndSettle();
      expect(state.firstInView, place);
    });
  });

  group('the contents', () {
    Finder byId(String id) => find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.identifier == id,
    );
    bool selected(WidgetTester tester, String id) =>
        tester.widget<Semantics>(byId(id)).properties.selected ?? false;

    /// Chapter 9's contents plus a section no class records.
    StudyGuide guideWithSilentSection() {
      final g = chapter09();
      return StudyGuide(
        overview: '',
        status: StudyGuideStatus.draft,
        series: g.series,
        chapter: g.chapter,
        title: g.title,
        sections: [
          ...g.sections,
          StudyGuideSection(
            summary: '',
            title: 'Not recorded',
            passages: [
              StudyGuidePassage(
                lines: const ['x'],
                blocks: [
                  StudyGuideBlock(
                    audio: const [],
                    kind: StudyGuideBlockKind.story,
                    title: 'Untimed',
                    text: 'A story.',
                  ),
                ],
              ),
            ],
          ),
        ],
      );
    }

    Future<
      ({
        ValueNotifier<int?> current,
        List<GuideContentsRow> jumps,
        List<GuideContentsRow> plays,
      })
    >
    pumpContents(
      WidgetTester tester, {
      int? block,
      VoidCallback? onClose,
    }) async {
      final contents = GuideContents.of(guideWithSilentSection(), const [
        class058,
        class059,
      ]);
      final current = ValueNotifier<int?>(block);
      final jumps = <GuideContentsRow>[], plays = <GuideContentsRow>[];
      await tester.pumpWidget(
        _app(
          GuideContentsView(
            contents: contents,
            current: current,
            onJump: jumps.add,
            onClose: onClose,
            playOf: (row) => switch (contents.startOf(row)?.start) {
              final start? => BlockPlay(
                start: start,
                onPressed: () => plays.add(row),
                otherClass: contents.startOf(row)!.lecture == class059
                    ? '059'
                    : null,
              ),
              null => null,
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      return (current: current, jumps: jumps, plays: plays);
    }

    testWidgets('sections with their titled blocks nested; pills name the '
        'class and time; none without a start', (tester) async {
      await pumpContents(tester);
      expect(find.text('Contents'), findsOneWidget);
      final guide = chapter09();
      for (final s in guide.sections) {
        expect(find.text(s.title, findRichText: true), findsOneWidget);
      }
      final film = find.text(
        'MASHAL · The film in the projector',
        findRichText: true,
      );
      expect(film, findsOneWidget);
      // Indented under its section.
      expect(
        tester.getTopLeft(film).dx,
        greaterThan(
          tester
              .getTopLeft(
                find.text(guide.sections[1].title, findRichText: true),
              )
              .dx,
        ),
      );
      expect(
        find.bySemanticsLabel('Mashal: The film in the projector'),
        findsOneWidget,
      );
      expect(find.text('Class 1 · 4:28'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Play this mashal, class 1, from 4:28'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Play this section, class 1, from 0:07'),
        findsOneWidget,
      );
      // The last section is class 059's, the guide's second: named so.
      expect(
        find.bySemanticsLabel(RegExp('Play this section, class 2, ')),
        findsOneWidget,
      );
      // The section no class records: rows, no pills.
      expect(find.text('STORY · Untimed', findRichText: true), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Play this story')), findsNothing);
      expect(byId('study-contents-section-4'), findsOneWidget);
      expect(
        tester
            .widget<Semantics>(byId('study-contents-section-0'))
            .properties
            .hint,
        'Show in guide',
      );
      expect(find.byTooltip('Close'), findsNothing);
    });

    testWidgets('the row the class is on is selected, its section dotted; '
        'both move with it; none for no block', (tester) async {
      final r = await pumpContents(tester, block: 4);
      expect(selected(tester, 'study-contents-block-4'), isTrue);
      expect(selected(tester, 'study-contents-section-1'), isFalse);
      final dot = find.byKey(const ValueKey('study-contents-dot'));
      expect(dot, findsOneWidget);
      // On its section's row.
      expect(
        tester
            .getRect(byId('study-contents-section-1'))
            .contains(tester.getCenter(dot)),
        isTrue,
      );
      r.current.value = 8;
      await tester.pumpAndSettle();
      expect(selected(tester, 'study-contents-block-4'), isFalse);
      expect(selected(tester, 'study-contents-section-3'), isTrue);
      expect(dot, findsNothing);
      r.current.value = null;
      await tester.pumpAndSettle();
      for (var s = 0; s < 5; s++) {
        expect(selected(tester, 'study-contents-section-$s'), isFalse);
      }
    });

    testWidgets('focus stays on a row as the marker moves onto and off '
        'it', (tester) async {
      final r = await pumpContents(tester);
      // The row's ink well's focus node.
      FocusNode focusOf(String id) {
        final focus = find
            .descendant(of: byId(id), matching: find.byType(Focus))
            .first;
        return Focus.of(
          tester.element(
            find
                .descendant(of: focus, matching: find.byType(MouseRegion))
                .first,
          ),
        );
      }

      final node = focusOf('study-contents-section-1');
      node.requestFocus();
      await tester.pump();
      expect(node.hasPrimaryFocus, isTrue);
      r.current.value = 3;
      await tester.pumpAndSettle();
      expect(selected(tester, 'study-contents-section-1'), isTrue);
      expect(focusOf('study-contents-section-1'), same(node));
      expect(node.hasPrimaryFocus, isTrue);
      r.current.value = null;
      await tester.pumpAndSettle();
      expect(node.hasPrimaryFocus, isTrue);
    });

    testWidgets('rows and pills can be pressed and focused by assistive '
        'technology', (tester) async {
      final handle = tester.ensureSemantics();
      final r = await pumpContents(tester);
      final pill = find.bySemanticsLabel(
        'Play this mashal, class 1, from 4:28',
      );
      final row = find.bySemanticsLabel('Mashal: The film in the projector');
      for (final f in [pill, row]) {
        final data = tester.getSemantics(f).getSemanticsData();
        expect(data.hasAction(SemanticsAction.tap), isTrue);
        expect(data.flagsCollection.isFocused, isNot(Tristate.none));
      }
      tester.semantics.tap(
        find.semantics.byLabel('Play this mashal, class 1, from 4:28'),
      );
      tester.semantics.tap(
        find.semantics.byLabel('Mashal: The film in the projector'),
      );
      expect(r.plays, [(section: 1, entry: 0)]);
      expect(r.jumps, [(section: 1, entry: 0)]);
      handle.dispose();
    });

    testWidgets('a row tapped asks to show it; its pill plays it', (
      tester,
    ) async {
      final r = await pumpContents(tester, onClose: () {});
      await _tapRow(
        tester,
        find.bySemanticsLabel('Mashal: The film in the projector'),
      );
      await _tapRow(tester, find.bySemanticsLabel(RegExp(r'^The answer is')));
      await tester.tap(
        find.bySemanticsLabel('Play this mashal, class 1, from 4:28'),
      );
      expect(r.jumps, [(section: 1, entry: 0), (section: 1, entry: null)]);
      expect(r.plays, [(section: 1, entry: 0)]);
      expect(find.byTooltip('Close'), findsOneWidget);
    });

    testWidgets('large text: the pill under its title', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpContents(tester);
      final title = tester.getRect(
        find.text('MASHAL · The film in the projector', findRichText: true),
      );
      final pill = tester.getRect(find.text('Class 1 · 4:28'));
      expect(pill.top, greaterThanOrEqualTo(title.bottom));
    });
  });

  group('the pane\'s contents', () {
    StudyGuide withDigression() => StudyGuide(
      overview: '',
      status: StudyGuideStatus.draft,
      series: 's',
      chapter: 'chapter_01',
      title: 'With a digression',
      sections: [
        for (var s = 0; s < 3; s++)
          StudyGuideSection(
            summary: '',
            title: 'Section $s',
            passages: [
              StudyGuidePassage(
                lines: ['l$s'],
                blocks: [
                  for (var b = 0; b < 4; b++)
                    StudyGuideBlock(
                      kind: s == 2 && b == 1
                          ? StudyGuideBlockKind.digression
                          : StudyGuideBlockKind.explanation,
                      title: s == 2 && b == 1 ? 'The aquifer' : null,
                      text: 'Block $s.$b. ${'word ' * 80}',
                      audio: [
                        StudyGuideAudio(
                          lecture: 'L',
                          start: s * 400.0 + b * 100,
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
      ],
    );

    testWidgets('a folded digression is unfolded when the contents jump '
        'to it', (tester) async {
      tester.view.physicalSize = const Size(400, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(_pane(guide: withDigression())));
      await tester.pumpAndSettle();
      final list = find.byKey(const ValueKey('study-guide-list'));
      final fold = find.byTooltip('Fold the digression');
      await tester.scrollUntilVisible(
        fold,
        200,
        scrollable: find
            .descendant(of: list, matching: find.byType(Scrollable))
            .first,
      );
      // Mid-pane, clear of the pinned strip.
      await Scrollable.ensureVisible(tester.element(fold), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(fold);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Show the digression'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('study-strip-contents')));
      await tester.pumpAndSettle();
      await _tapRow(tester, find.bySemanticsLabel('Digression: The aquifer'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byTooltip('Show the digression'), findsNothing);
      expect(fold, findsOneWidget);
      final pane = tester.state<StudyGuidePaneState>(
        find.byType(StudyGuidePane),
      );
      expect(pane.topOf(pane.items.itemOfBlock(9)!), closeTo(0.15, 0.01));
    });

    testWidgets('a guide without sections has no "Contents"', (tester) async {
      await tester.pumpWidget(
        _app(
          _pane(
            guide: StudyGuide(
              overview: '',
              status: StudyGuideStatus.draft,
              series: 's',
              chapter: 'c',
              title: 'Empty',
              sections: const [],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Empty'), findsOneWidget);
      expect(find.byKey(const ValueKey('study-contents')), findsNothing);
    });

    testWidgets('handed another guide while open: the contents close', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(_pane(guide: chapter09())));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('study-contents')));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      await tester.pumpWidget(_app(_pane(guide: withDigression())));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(tester.takeException(), isNull);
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

  test('a lecture divider names the recording when the part title only '
      'numbers it', () {
    const id = '059 Tape015-Side1-Ch9.mp3';
    expect(lectureDividerTitle(id, 'Part 2'), 'Tape015 Side1');
    expect(lectureDividerTitle(id, null), 'Tape015 Side1');
    expect(lectureDividerTitle(id, 'Tape 15, side 1'), 'Tape 15, side 1');
    expect(lectureDividerTitle('12.mp3', 'Part 2'), 'Part 2');
    expect(lectureDividerTitle('12.mp3', null), isNull);
  });

  test('the status line', () {
    expect(
      guideStatusLine(
        englishWords,
        teacher: 'Rabbi Yossi Markel',
        status: 'draft',
        provenance: 'generated',
      ),
      'Rabbi Yossi Markel · AI draft, not reviewed',
    );
    expect(guideStatusLine(englishWords, status: 'reviewed'), 'Reviewed');
    expect(
      guideStatusLine(englishWords, status: 'draft'),
      'Draft, not reviewed',
    );
    expect(
      guideStatusLine(englishWords, status: 'edited', provenance: 'generated'),
      'Edited AI draft, not reviewed',
    );
    expect(incipitOf('א ב ג ד ה ו ז'), 'א ב ג ד ה…');
    expect(incipitOf('א ב'), 'א ב');
  });
}

const _text = 'No audio.';
