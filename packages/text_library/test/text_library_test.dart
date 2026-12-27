import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_library/text_library.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_testing.dart';

ContentsChapter _chapter(String key, [int? number]) => ContentsChapter(
  key: key,
  name: number == null ? 'Maamar $key' : 'Chapter $number',
  number: number,
);

final _library = TextLibrary([
  ContentsNode(
    id: 'rambam',
    name: 'Rambam',
    otherName: 'רמב"ם',
    nodes: [
      ContentsNode(
        id: 'ahavah',
        name: 'Sefer Ahavah',
        nodes: [
          ContentsNode(
            id: 'shema',
            name: 'Krias Shema',
            chapters: [_chapter('s1', 1), _chapter('s2', 2)],
          ),
        ],
        chapters: [_chapter('order')],
      ),
    ],
  ),
  ContentsNode(id: 'tanya', name: 'Tanya', chapters: [_chapter('t1', 1)]),
]);

void main() {
  late GoRouter router;

  Future<void> pump(WidgetTester tester, {ReadingPlace? lastRead}) async {
    final settings = MemoryTextSettingsStore();
    await settings.write(TextSettings(lastRead: lastRead));
    router = GoRouter(
      initialLocation: TextRoutes.home,
      routes: [
        ShellRoute(
          builder: (_, _, child) => Scaffold(body: child),
          routes: [libraryRoute()],
        ),
      ],
    );
    addTearDown(router.dispose);
    final downloads = FakeDownloadService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...textReaderOverrides(
            source: FakeTextSource(
              text: const [
                TextNode(
                  children: [TextLine(id: 'l1', text: 'שמע ישראל')],
                ),
              ],
              keys: _library.chapterKeys,
            ),
            settings: settings,
          ),
          ...textLibraryOverrides(
            (_) => _library,
            classCount: (_) =>
                (key) => key == 's2' ? 3 : 0,
          ),
          contentDataSourceProvider.overrideWithValue(FakeContent()),
          playbackProvider.overrideWith(FakeReaderPlayback.new),
          userStateDataSourceProvider.overrideWithValue(
            FakeUserStateDataSource(),
          ),
          downloadServiceProvider.overrideWithValue(downloads),
          allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  test('chapters are in the order of the books, each with its way down', () {
    expect(_library.chapterKeys, ['s1', 's2', 'order', 't1']);
    expect(_library.pathOfChapter('s1').map((n) => n.id), [
      'rambam',
      'ahavah',
      'shema',
    ]);
    expect(_library.chaptersOfBookOf('s1'), ['s1', 's2', 'order']);
    expect(_library.books.first.chapterCount, 3);
    expect(_library.pathOfChapter('none'), isEmpty);
  });

  test('a numbered chapter is named with the part it is counted in', () {
    expect(_library.fullName('s2'), 'Krias Shema · Chapter 2');
    expect(_library.fullName('order'), 'Maamar order');
  });

  test('two parts or chapters by one id are refused', () {
    ContentsNode node(String id, String key) =>
        ContentsNode(id: id, name: id, chapters: [_chapter(key)]);
    expect(
      () => TextLibrary([node('a', '1'), node('a', '2')]),
      throwsArgumentError,
    );
    expect(
      () => TextLibrary([node('a', '1'), node('b', '1')]),
      throwsArgumentError,
    );
  });

  testWidgets('from the books down to a chapter, and back up', (tester) async {
    await pump(tester);
    expect(find.textContaining('3 chapters'), findsOneWidget);
    await tap(tester, find.text('Rambam'));
    await tap(tester, find.text('Sefer Ahavah'));
    expect(find.text('Maamar order'), findsOneWidget);
    await tap(tester, find.text('Krias Shema'));
    expect(find.text('3'), findsOneWidget, reason: "the chapter's classes");
    await tap(tester, find.text('2'));
    expect(find.text('Krias Shema · Chapter 2'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, contentsLocation('shema'));
    await tap(tester, find.text('Rambam'));
    expect(router.state.uri.path, contentsLocation('rambam'));
  });

  testWidgets('chapters without classes are quieter, and say so', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    await tap(tester, find.text('Rambam'));
    await tap(tester, find.text('Sefer Ahavah'));
    final scheme = Theme.of(tester.element(find.text('Maamar order')))
        .colorScheme;
    Color? colorOf(String text) =>
        tester.widget<Text>(find.text(text)).style?.color;
    // A class is on another of the book's pages.
    expect(colorOf('Maamar order'), scheme.onSurfaceVariant);
    expect(
      find.bySemanticsLabel(RegExp('^Maamar order, no classes')),
      findsOneWidget,
    );

    await tap(tester, find.text('Krias Shema'));
    expect(colorOf('1'), scheme.onSurfaceVariant);
    expect(colorOf('2'), isNot(scheme.onSurfaceVariant));
    expect(find.bySemanticsLabel('Chapter 1, no classes'), findsOneWidget);
    expect(find.bySemanticsLabel('Chapter 2, 3 classes'), findsOneWidget);

    // No chapter of this book has any, so none stands out.
    router.go(contentsLocation('tanya'));
    await tester.pumpAndSettle();
    expect(colorOf('1'), isNot(scheme.onSurfaceVariant));
    expect(find.bySemanticsLabel('Chapter 1'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets("a book's last chapter doesn't lead into the next book", (
    tester,
  ) async {
    await pump(tester);
    router.go(TextRoutes.chapter('order'));
    await tester.pumpAndSettle();
    expect(find.text('Krias Shema · Chapter 2'), findsOneWidget);
    expect(find.text('Tanya · Chapter 1'), findsNothing);
  });

  testWidgets('the home says which book the reader left off in', (
    tester,
  ) async {
    await pump(tester, lastRead: const ReadingPlace('s1', 'l1'));
    expect(find.text('Continue reading · Rambam'), findsOneWidget);
    expect(find.text('Krias Shema · Chapter 1'), findsOneWidget);
  });

  testWidgets('a part that is not there says so', (tester) async {
    await pump(tester);
    router.go(contentsLocation('gone'));
    await tester.pumpAndSettle();
    expect(find.text('Not in the library'), findsOneWidget);
  });
}
