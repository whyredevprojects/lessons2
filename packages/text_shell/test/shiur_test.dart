import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart' show PlaybackPositionItem;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/reader/shiur.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';
import 'package:text_shell/text_shell_testing.dart';

ChapterAlignmentsLecture _part(
  String id,
  String shiur,
  String teacher, {
  String number = '',
  double start = 0,
}) => ChapterAlignmentsLecture(
  id: id,
  url: 'u/$id',
  title: 'Title $id',
  seriesId: shiur,
  series: 'Shiur $shiur',
  teacher: teacher,
  part: number,
  durationSeconds: 1000,
  alignment: '',
  chapterStartSeconds: start,
);

ChapterAlignmentsRef _ref(int lecture, double start) => ChapterAlignmentsRef(
  lecture: lecture,
  startSeconds: start,
  endSeconds: start + 10,
  confidence: 1,
);

/// Rabbi D taught it twice: in 5770 in two parts, that read all of it, and in
/// 5774 in one, that skips the last line. Rabbi W taught it once.
final _data = ChapterAlignments(
  chapter: 'chapter_01',
  lectures: [
    _part('a1', 'd70', 'D', number: '1', start: 30),
    _part('a2', 'd70', 'D', number: '2'),
    _part('b1', 'd74', 'D', number: '1'),
    _part('w1', 'w', 'W'),
  ],
  lines: [
    ChapterAlignmentsLine(
      lineId: 'l1',
      refs: [_ref(3, 5), _ref(0, 40), _ref(2, 60)],
    ),
    ChapterAlignmentsLine(lineId: 'l2', refs: [_ref(0, 90), _ref(2, 120)]),
    ChapterAlignmentsLine(lineId: 'l3', refs: [_ref(3, 50), _ref(1, 20)]),
  ],
);

final _parts = partsOf(_data, 'd70');

PlaybackPositionItem _at(String id, int seconds, {int day = 1}) =>
    PlaybackPositionItem(
      lectureId: id,
      position: Duration(seconds: seconds),
      duration: const Duration(seconds: 1000),
      updatedAt: DateTime(2026, 1, day),
    );

ShiurStart? _start(
  List<PlaybackPositionItem> saved, {
  bool Function(String)? on,
  bool Function(String)? beside,
}) => shiurStart(
  _data,
  _parts,
  {for (final s in saved) s.lectureId: s},
  on: on,
  beside: beside,
);

void main() {
  group('where a shiur starts', () {
    test('at its first part\'s place on the chapter', () {
      expect(
        _start(const []),
        ShiurStart(_parts[0], const Duration(seconds: 30), resumes: false),
      );
      // Heard only before it came to this chapter.
      expect(_start([_at('a1', 20)])!.resumes, isFalse);
    });

    test('goes on in the part heard last', () {
      expect(
        _start([_at('a1', 500, day: 2), _at('a2', 70)]),
        ShiurStart(_parts[0], const Duration(seconds: 500), resumes: true),
      );
    });

    test('a finished part leads to the next, and the last to the start', () {
      expect(
        _start([_at('a1', 1000)]),
        ShiurStart(_parts[1], Duration.zero, resumes: true),
      );
      expect(_start([_at('a2', 1000)])!.part.id, 'a1');
    });

    test('a part that went on into another chapter is done here', () {
      expect(_start([_at('a1', 500)], on: (_) => true)!.part.id, 'a2');
      expect(
        _start([_at('a1', 95)], on: (_) => true)!.at,
        const Duration(seconds: 95),
      );
    });

    test('a part that reads no line is done where it comes to the next '
        'chapter', () {
      final data = ChapterAlignments(
        chapter: 'chapter_01',
        lectures: [_part('u', 'u', 'D', start: 30)],
        lines: const [],
      );
      ShiurStart? start(int saved, {Duration? leaves}) => shiurStart(
        data,
        data.lectures,
        {'u': _at('u', saved)},
        on: (_) => true,
        leaves: (_) => leaves,
      );
      const next = Duration(seconds: 200);
      expect(start(100, leaves: next)!.at, const Duration(seconds: 100));
      expect(start(300, leaves: next)!.at, const Duration(seconds: 30));
      expect(start(300)!.at, const Duration(seconds: 300));
    });

    test('not with a class on the chapter beside', () {
      expect(_start(const [], beside: (id) => id == 'a1')!.part.id, 'a2');
      expect(_start(const [], beside: (_) => true)!.part.id, 'a1');
    });
  });

  test('a shiur says how much of the text it reads', () {
    expect(
      {for (final s in shiurimOn(_data)) s.series.id: s.whole},
      {'d70': true, 'd74': false, 'w': false},
    );
  });

  test(
    'a shiur of a part whose lines are not known is not said to skip any',
    () {
      final data = ChapterAlignments(
        chapter: 'chapter_01',
        lectures: [..._data.lectures, _part('u1', 'u', 'U')],
        lines: _data.lines,
      );
      expect(
        shiurimOn(data).singleWhere((s) => s.series.id == 'u').whole,
        isTrue,
      );
    },
  );

  test('parts go by number, or by place where numbers repeat', () {
    expect(partName(englishWords, _parts[1], _parts), 'Part 2');
    final twice = [_parts[0], _part('x', 'd70', 'D', number: '1')];
    expect(partName(englishWords, twice[1], twice), contains('2/2'));
  });

  group('in the reader', () {
    Future<ProviderContainer> open(
      WidgetTester tester, {
      Map<String, PlaybackPositionItem> saved = const {},
      Map<String, Object> prefs = const {},
      (String, Duration)? playing,
      double width = 390,
      ChapterAlignments? alignments,
    }) async {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final state = FakeUserStateDataSource(
        savedDuration: const Duration(seconds: 1000),
      );
      for (final s in saved.values) {
        state.savePosition(s.lectureId, s.position);
      }
      final c = await readerTestContainer(
        text: const [
          TextNode(
            children: [
              TextLine(id: 'l1', text: 'א'),
              TextLine(id: 'l2', text: 'ב'),
              TextLine(id: 'l3', text: 'ג'),
            ],
          ),
        ],
        alignments: alignments ?? _data,
        prefs: prefs,
        playing: playing,
        userState: state,
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(ReaderTestApp(container: c));
      await tester.pumpAndSettle();
      return c;
    }

    final start = find.byKey(const ValueKey('reader-start'));
    final picker = find.byKey(const ValueKey('reader-shiur'));

    testWidgets('a class with no lines is picked and played, with nothing to '
        'follow', (tester) async {
      final c = await open(
        tester,
        alignments: ChapterAlignments(
          chapter: 'chapter_01',
          lectures: [_part('u1', 'u', 'U')],
          lines: const [],
        ),
      );
      FilterChip follow() =>
          tester.widget(find.byKey(const ValueKey('reader-follow-along')));
      expect(follow().onSelected, isNull);
      await tester.tap(find.byKey(const ValueKey('reader-class')));
      await tester.pumpAndSettle();
      expect(find.textContaining(englishWords.noFollowAlong), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('reader-class-u1')));
      await tester.pumpAndSettle();
      expect(c.read(playbackProvider).currentLecture?.id, 'u1');
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(c.read(playbackProvider).isPlaying, isTrue);
      expect(follow().onSelected, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('choosing a shiur starts nothing; Start does', (tester) async {
      final c = await open(tester);
      await tester.tap(picker);
      await tester.pumpAndSettle();
      // Shiurim, never recordings: the teacher of two, open, and the other.
      expect(find.text('2 shiurim'), findsOneWidget);
      expect(find.textContaining('2 parts · 33 min'), findsOneWidget);
      expect(find.textContaining('Title '), findsNothing);
      expect(find.textContaining('Not the whole text'), findsNWidgets(2));
      await tester.tap(find.byKey(const ValueKey('reader-shiur-d74')));
      await tester.pumpAndSettle();
      expect(c.read(playbackProvider).currentLecture, isNull);
      expect(c.read(textSettingsProvider).preferredSeriesId, 'd74');
      expect(find.text('Shiur d74'), findsOneWidget);
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(c.read(playbackProvider).currentLecture?.id, 'b1');
      expect(c.read(playbackProvider).isPlaying, isTrue);
      // The player has the controls from here.
      expect(start, findsNothing);
    });

    testWidgets('goes on where it was left, in the part it was', (
      tester,
    ) async {
      final c = await open(tester, saved: {'a2': _at('a2', 25)});
      expect(find.text('Continue'), findsOneWidget);
      expect(find.byTooltip('Continue from 0:25'), findsOneWidget);
      expect(find.text('Part 2'), findsOneWidget);
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(c.read(playbackProvider).currentLecture?.id, 'a2');
      expect(c.read(playbackProvider).position, const Duration(seconds: 25));
    });

    testWidgets('another shiur takes over a playing one at its line', (
      tester,
    ) async {
      final c = await open(
        tester,
        playing: ('a1', const Duration(seconds: 95)),
      );
      await tester.tap(picker);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('reader-shiur-d74')));
      await tester.pumpAndSettle();
      expect(c.read(playbackProvider).currentLecture?.id, 'b1');
      expect(c.read(playbackProvider).position, const Duration(seconds: 120));
    });

    testWidgets('a line the shiur skips plays its teacher\'s other one', (
      tester,
    ) async {
      final c = await open(tester, prefs: {'preferredSeriesId': 'd74'});
      await tester.tap(find.byType(LinePlayButton).last);
      await tester.pumpAndSettle();
      // Not W's, though the data has it first.
      expect(c.read(playbackProvider).currentLecture?.id, 'a2');
    });

    testWidgets('a teacher saved by their id alone is still found', (
      tester,
    ) async {
      final c = await open(tester, prefs: {'preferredSeriesId': 'W'});
      expect(c.read(readerTeacherProvider('chapter_01'))?.id, 'w');
    });

    testWidgets('fits a small phone', (tester) async {
      await open(tester, width: 320, saved: {'a2': _at('a2', 25)});
      expect(tester.takeException(), isNull);
    });
  });
}
