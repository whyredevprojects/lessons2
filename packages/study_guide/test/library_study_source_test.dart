import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:study_guide/study_guide.dart';
import 'package:app_shell/lecture_library.dart' show readingSettingsProvider;
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_testing.dart';

import 'fixtures.dart';

// An app of many books and teachers: guides by the chapter
// (LibraryStudySource), of any teacher.

const _key = 'chapter_09';

class _Library extends LibraryStudySource {
  final asked = <String>[];

  @override
  Future<StudyIndex?> indexOf(String chapterKey) async {
    asked.add(chapterKey);
    return chapterKey == _key ? index() : const StudyIndex(series: []);
  }

  @override
  Future<StudyGuide?> chapter(String file) async => chapter09();

  @override
  Future<Map<String, String>> notices(String file) async => {
    class059: 'A poor recording.',
  };
}

Future<(ProviderContainer, _Library)> _pump(
  WidgetTester tester, {
  String key = _key,
  bool configured = true,
  bool view = true,
}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final library = _Library();
  final container = await readerTestContainer(
    text: const [
      TextNode(
        children: [TextLine(id: 'a', text: 'א')],
      ),
    ],
    chapterKeys: const ['chapter_08', _key, 'other_book_01'],
    plugins: [StudyGuidePlugin(source: library, anyTeacher: configured)],
    overrides: [
      siblingChapterKeysProvider.overrideWith(
        (ref, key) async => const ['chapter_08', _key],
      ),
      chapterNameProvider.overrideWithValue(
        (key, _) => 'A very long name of a part of a book, which is $key',
      ),
    ],
  );
  addTearDown(container.dispose);
  if (view)
    await container.read(studyGuideViewPref.provider.notifier).set(true);
  await tester.pumpWidget(ReaderTestApp(container: container, chapterKey: key));
  await tester.pumpAndSettle();
  return (container, library);
}

void main() {
  testWidgets('a guide with no teacher picked', (tester) async {
    final (container, library) = await _pump(tester);
    expect(find.byType(StudyGuidePane), findsOneWidget);
    // Only of the chapter opened.
    expect(library.asked, [_key]);
    // What the source says about one class, by its number.
    expect(
      find.text('Class 2: ${isolated('A poor recording.')}'),
      findsOneWidget,
    );

    await container.read(studyGuideViewPref.provider.notifier).set(false);
    await tester.pumpAndSettle();
    expect(find.byType(StudyGuidePane), findsNothing);
  });

  testWidgets('the book\'s last chapter doesn\'t lead into the next book', (
    tester,
  ) async {
    await _pump(tester);
    final pane = tester.widget<StudyGuidePane>(find.byType(StudyGuidePane));
    expect(pane.previous?.key, 'chapter_08');
    expect(pane.next, isNull);
  });

  testWidgets('the view is off until turned on', (tester) async {
    final (container, library) = await _pump(tester, view: false);
    expect(container.read(studyGuideViewPref.provider), isFalse);
    expect(find.byType(StudyGuidePane), findsNothing);
    // Finding a chapter's guides can be a download of megabytes.
    expect(library.asked, isEmpty);

    await container.read(studyGuideViewPref.provider.notifier).set(true);
    await tester.pumpAndSettle();
    expect(find.byType(StudyGuidePane), findsOneWidget);
  });

  testWidgets('Settings offers the view, though no guide is known up front', (
    tester,
  ) async {
    final (container, _) = await _pump(tester, view: false);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => Column(
                children: [
                  for (final row in ref.watch(readingSettingsProvider))
                    ?row(context, ref),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-study-guide')));
    await tester.pumpAndSettle();
    expect(container.read(studyGuideViewPref.provider), isTrue);
  });

  testWidgets('only an app that asks shows any teacher\'s', (tester) async {
    final (container, _) = await _pump(tester, configured: false);
    expect(container.read(studyGuideChoiceProvider(_key)), isA<NoGuide>());
    expect(find.byType(StudyGuidePane), findsNothing);
  });

  testWidgets('a chapter without a guide', (tester) async {
    final (container, _) = await _pump(tester, key: 'chapter_08');
    final choice = container.read(studyGuideChoiceProvider('chapter_08'));
    expect(find.byType(StudyGuidePane), findsNothing);
    expect(
      studyGuideAvailability(englishWords, choice, byChapter: true),
      startsWith('None of the classes'),
    );
  });

  testWidgets('long chapter names fit the guide\'s foot', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 320,
          child: GuideFooter(
            previous: (key: 'a', label: 'A very long name ' * 5),
            next: (key: 'b', label: 'Another very long name ' * 5),
            onOpen: (_) {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  test('a notice says which classes it is about, unless all', () {
    expect(guideNotices(englishWords, {'a': 'x', 'b': 'x'}, ['a', 'b']), ['x']);
    expect(
      guideNotices(
        englishWords,
        {'a': 'x', 'b': 'y', 'c': 'x'},
        ['a', 'b', 'c'],
      ),
      ['Classes 1, 3: ${isolated('x')}', 'Class 2: ${isolated('y')}'],
    );
    expect(guideNotices(englishWords, const {}, ['a']), isEmpty);
  });

  test('guides that aren\'t of numbered chapters are listed by name', () {
    const chapter = StudyIndexChapter(
      chapter: 'tanya:12',
      path: 'x',
      status: StudyIndexChapterStatus.draft,
      lectures: [],
    );
    StudyIndexSeries series(String id, String teacher) => StudyIndexSeries(
      id: id,
      catalogSeriesId: id,
      teacher: teacher,
      title: '',
      chapters: const [chapter],
    );
    expect(
      studyGuideAvailability(
        englishWords,
        NoGuide(
          NoGuideReason.playingHasNone,
          guided: [
            series('1', 'Reb A'),
            series('2', 'Reb A'),
            series('3', 'Reb B'),
          ],
        ),
      ),
      contains('(${isolated('Reb A')}; ${isolated('Reb B')})'),
    );
  });
}
