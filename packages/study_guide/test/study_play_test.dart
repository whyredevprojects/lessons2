import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_guide/study_guide.dart';

// Going back from the guide to the class: the play buttons of phrases,
// sections and the overview, and the phrases the class is saying.

Widget _app(Widget child) => MaterialApp(home: Scaffold(body: child));

const _a = '058 Tape014-Side2-Ch9.mp3';
const _b = '059 Tape015-Side1-Ch9.mp3';

StudyGuidePhrase _phrase(String he, {String? en, StudyGuideAudio? audio}) =>
    StudyGuidePhrase(
      he: he,
      en: en,
      lecture: audio?.lecture,
      start: audio?.start,
      end: audio?.end,
      lines: const ['l1'],
    );

/// A section read first by class [_b]'s phrases (at 30 s), then taught by
/// a block of class [_a] (at 10 s); then a second section; with the class
/// summing the chapter up in both classes.
StudyGuide _guide() => StudyGuide(
  status: StudyGuideStatus.draft,
  series: 's',
  chapter: 'chapter_09',
  title: 'Guide',
  overview: 'The chapter in short.',
  overviewAudio: const [
    StudyGuideAudio(lecture: _a, start: 1.02, end: 93),
    StudyGuideAudio(lecture: _b, start: 1129.2, end: 1318.18),
  ],
  sections: [
    StudyGuideSection(
      summary: '',
      title: 'First',
      passages: [
        StudyGuidePassage(
          lines: const ['l1'],
          phrases: [
            _phrase('והנה'),
            _phrase(
              'ידוע המאמר',
              en: 'It is known',
              audio: const StudyGuideAudio(lecture: _b, start: 30.5, end: 40),
            ),
          ],
          blocks: [
            StudyGuideBlock(
              kind: StudyGuideBlockKind.explanation,
              text: 'An explanation.',
              audio: const [StudyGuideAudio(lecture: _a, start: 70, end: 90)],
            ),
          ],
        ),
      ],
    ),
    StudyGuideSection(
      summary: '',
      title: 'Second',
      passages: [
        StudyGuidePassage(
          lines: const ['l2'],
          blocks: [
            StudyGuideBlock(
              kind: StudyGuideBlockKind.explanation,
              text: 'Another.',
              audio: const [StudyGuideAudio(lecture: _a, start: 200, end: 260)],
            ),
          ],
        ),
      ],
    ),
  ],
);

Widget _pane(
  StudyGuide guide, {
  void Function(String, double)? onPlay,
  ValueListenable<PhrasesSaid?>? said,
  String? playing,
  List<String> lectures = const [_a, _b],
}) => StudyGuidePane(
  guide: guide,
  current: ValueNotifier(const {}),
  plays: ValueNotifier(0),
  progress: ValueNotifier(null),
  onPlay: (l, s, {asIs = false}) {
    onPlay?.call(l, s);
    return true;
  },
  onReveal: (_) {},
  onOpenChapter: (_) {},
  said: said,
  playing: playing,
  lectures: lectures,
);

Finder _row(int i) => find.byKey(ValueKey('study-phrase-$i'));

void main() {
  group('the model and the rules', () {
    test('the overview\'s audio is read; none reads as empty', () {
      Map<String, Object?> guide([List<Object>? audio]) => {
        'schemaVersion': 1,
        'series': 's',
        'chapter': 'chapter_10',
        'title': 't',
        'status': 'draft',
        'overview': 'o',
        'overviewAudio': ?audio,
        'sections': <Object>[],
      };
      final g = parseStudyGuide(
        jsonEncode(
          guide([
            {'lecture': _a, 'start': 1.02, 'end': 93},
          ]),
        ),
      );
      expect(parseStudyGuide(jsonEncode(guide())).overviewAudios, isEmpty);
      expect(g.overviewAudios, hasLength(1));
      expect(g.overviewAudios.single.lecture, _a);
      expect(g.overviewAudios.single.start, 1.02);
    });

    test('the phrases a class is saying: its own, while their stretch '
        'holds the moment', () {
      final t = PhraseTimeline(_guide(), _b);
      expect(t.at(30), PhrasesSaid.none);
      expect(t.at(30.5).keys, {(section: 0, passage: 0, phrase: 1)});
      expect(t.at(39.9).inPassage(0, 0), {1});
      expect(t.at(40), PhrasesSaid.none);
      expect(PhraseTimeline(_guide(), _a).isEmpty, isTrue);
      expect(
        PhrasesSaid({(section: 0, passage: 0, phrase: 1)}),
        PhrasesSaid({(section: 0, passage: 0, phrase: 1)}),
      );
    });

    test('highlighted: the phrases on the lines being read and those said', () {
      final phrases = _guide().sections[0].passages[0].phraseList;
      expect(highlightedPhrases(phrases, const {}, const {}), isEmpty);
      expect(highlightedPhrases(phrases, const {'l1'}, const {}), {0, 1});
      expect(highlightedPhrases(phrases, const {}, const {1, 9}), {1});
    });

    test('a section starts at its first anchored item in class order', () {
      final section = _guide().sections[0];
      expect(sectionStart(section, const [_a, _b])?.start, 70);
      expect(sectionStart(section, const [_b, _a])?.start, 30.5);
      // Unknown classes go in the order the section cites them: its
      // phrases first.
      expect(sectionStart(section, const [])?.lecture, _b);
      expect(
        sectionStart(
          StudyGuideSection(
            summary: '',
            title: 'none',
            passages: [
              StudyGuidePassage(
                blocks: const [],
                lines: const ['x'],
                phrases: [_phrase('א')],
              ),
            ],
          ),
          const [],
        ),
        isNull,
      );
    });
  });

  group('a phrase\'s play button', () {
    for (final two in [false, true]) {
      testWidgets('in the start margin, with its time; none for a phrase '
          'he only reads, whose text still lines up (${two ? 'two '
                    'columns' : 'stacked'})', (tester) async {
        final played = <double>[];
        var revealed = 0;
        final phrases = _guide().sections[0].passages[0].phraseList;
        await tester.pumpWidget(
          _app(
            PhraseTable(
              phrases: phrases,
              current: ValueNotifier(const {}),
              fontScale: 1,
              expanded: true,
              onToggle: () {},
              twoColumns: two,
              knownLines: const {'l1'},
              onReveal: (_) => revealed++,
              playOf: (i) => switch (phrases[i].audio) {
                final a? => BlockPlay(
                  start: a.start!,
                  onPressed: () => played.add(a.start!),
                ),
                null => null,
              },
            ),
          ),
        );
        expect(find.bySemanticsLabel('Play from 0:30'), findsOneWidget);
        expect(find.text('0:30'), findsOneWidget);
        expect(
          find.descendant(of: _row(0), matching: find.byType(InkWell)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: _row(1),
            matching: find.byIcon(Icons.play_arrow_rounded),
          ),
          findsOneWidget,
        );
        // The button in the margin, before the text; both rows' Hebrew
        // ends at the same place.
        final button = tester.getRect(find.bySemanticsLabel('Play from 0:30'));
        expect(button.right, lessThanOrEqualTo(BlockView.marginWidth));
        expect(
          tester.getRect(find.text('והנה')).right,
          closeTo(tester.getRect(find.text('ידוע המאמר')).right, 0.5),
        );
        await tester.tap(find.bySemanticsLabel('Play from 0:30'));
        expect(played, [30.5]);
        expect(revealed, 0);
        // Tapping its Hebrew still shows its line, and plays nothing.
        await tester.tap(find.text('ידוע המאמר'));
        expect(revealed, 1);
        expect(played, [30.5]);
      });
    }

    testWidgets('in the pane: plays its class from where he gives the '
        'English; hollow, naming the class, when another plays', (
      tester,
    ) async {
      final plays = <(String, double)>[];
      await tester.pumpWidget(
        _app(_pane(_guide(), onPlay: (l, s) => plays.add((l, s)))),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Play from 0:30'));
      expect(plays, [(_b, 30.5)]);

      await tester.pumpWidget(_app(_pane(_guide(), playing: _a)));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Play class 059 from 0:30'), findsOneWidget);
      expect(
        find.descendant(
          of: _row(1),
          matching: find.byIcon(Icons.play_arrow_outlined),
        ),
        findsOneWidget,
      );
    });

    testWidgets('while he says it: highlighted, and its button replays', (
      tester,
    ) async {
      final said = ValueNotifier<PhrasesSaid?>(null);
      await tester.pumpWidget(_app(_pane(_guide(), said: said, playing: _b)));
      await tester.pumpAndSettle();
      bool selected(int i) => tester
          .widget<Semantics>(
            find
                .descendant(
                  of: _row(i),
                  matching: find.byWidgetPredicate(
                    (w) => w is Semantics && w.properties.selected != null,
                  ),
                )
                .first,
          )
          .properties
          .selected!;
      expect(selected(1), isFalse);
      expect(find.byIcon(Icons.replay), findsNothing);
      said.value = PhrasesSaid({(section: 0, passage: 0, phrase: 1)});
      await tester.pumpAndSettle();
      expect(selected(1), isTrue);
      expect(selected(0), isFalse);
      expect(
        find.descendant(of: _row(1), matching: find.byIcon(Icons.replay)),
        findsOneWidget,
      );
      said.value = null;
      await tester.pumpAndSettle();
      expect(selected(1), isFalse);
      expect(find.byIcon(Icons.replay), findsNothing);
    });
  });

  group('a section\'s play button', () {
    testWidgets('plays the section from its first anchored item in class '
        'order; a section with none has none', (tester) async {
      final plays = <(String, double)>[];
      await tester.pumpWidget(
        _app(_pane(_guide(), onPlay: (l, s) => plays.add((l, s)))),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Play this section from 1:10'));
      expect(plays, [(_a, 70.0)]);
      expect(find.bySemanticsLabel('Play this section from 3:20'), findsOne);

      final none = StudyGuide(
        overview: '',
        status: StudyGuideStatus.draft,
        series: 's',
        chapter: 'chapter_09',
        title: 'Guide',
        sections: [
          StudyGuideSection(
            summary: '',
            title: 'Unrecorded',
            passages: [
              StudyGuidePassage(
                blocks: const [],
                lines: const ['x'],
                phrases: [_phrase('א')],
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(_app(_pane(none)));
      await tester.pumpAndSettle();
      expect(find.text('Unrecorded'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Play this section')), findsNothing);
    });

    testWidgets('another class: named in its label', (tester) async {
      await tester.pumpWidget(
        _app(_pane(_guide(), playing: _b, lectures: const [_a, _b])),
      );
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Play this section, class 058, from 1:10'),
        findsOneWidget,
      );
    });
  });

  group('the overview', () {
    testWidgets('opened: "Hear him sum it up", a button for each class', (
      tester,
    ) async {
      final plays = <(String, double)>[];
      await tester.pumpWidget(
        _app(_pane(_guide(), playing: _a, onPlay: (l, s) => plays.add((l, s)))),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hear him sum it up'), findsNothing);
      await tester.tap(find.text('Chapter overview'));
      await tester.pumpAndSettle();
      expect(find.text('Hear him sum it up'), findsOneWidget);
      expect(find.text('Class 1 · 0:01'), findsOneWidget);
      expect(find.text('Class 2 · 18:49'), findsOneWidget);
      expect(find.bySemanticsLabel('Play from 0:01'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Play class 059 from 18:49'));
      expect(plays, [(_b, 1129.2)]);
    });

    testWidgets('one class: just its time; none without overview audio', (
      tester,
    ) async {
      final g = _guide();
      final one = StudyGuide(
        status: StudyGuideStatus.draft,
        series: g.series,
        chapter: g.chapter,
        title: g.title,
        overview: g.overview,
        overviewAudio: [g.overviewAudios.first],
        sections: g.sections,
      );
      await tester.pumpWidget(_app(_pane(one)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chapter overview'));
      await tester.pumpAndSettle();
      expect(find.text('0:01'), findsOneWidget);
      expect(find.bySemanticsLabel('Play from 0:01'), findsOneWidget);

      final none = StudyGuide(
        status: StudyGuideStatus.draft,
        series: g.series,
        chapter: g.chapter,
        title: g.title,
        overview: g.overview,
        sections: g.sections,
      );
      await tester.pumpWidget(_app(_pane(none)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chapter overview'));
      await tester.pumpAndSettle();
      expect(find.text('The chapter in short.', findRichText: true), findsOne);
      expect(find.text('Hear him sum it up'), findsNothing);
    });
  });
}
