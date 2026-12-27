import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart' show FakeUserStateDataSource;
import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/pages/text_home_page.dart';
import 'package:text_shell/src/plugin/plugin_providers.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';

final _chapters = <String, Chapter>{
  'chapter_01': [
    const TextNode(
      label: 'פתיחה',
      children: [TextLine(id: 'l1', text: 'שורה ראשונה1 של הפרק')],
    ),
    const TextNode(
      label: 'בינה',
      children: [
        TextNode(
          label: 'אורך',
          children: [TextLine(id: 'l2', text: 'שורה שניה')],
        ),
      ],
    ),
  ],
  'chapter_02': [
    const TextNode(
      children: [TextLine(id: 'l3', text: 'פתח דברי הפרק השני')],
    ),
  ],
};

/// Chapter 1's contents as a layout with sections would give them.
final class _Chapter1Contents implements ChapterContents {
  const _Chapter1Contents();

  @override
  List<ContentsEntry> get entries => const [
    ContentsEntry(marker: '1', title: 'פתיחה', lineId: 'l1'),
    ContentsEntry(marker: '2', title: 'בינה', lineId: 'l2'),
    ContentsEntry(marker: '2.1', title: 'אורך', depth: 1, lineId: 'l2'),
  ];

  @override
  String? get summary => 'פתיחה · בינה';

  @override
  ContentsEntry? entryAt(String lineId) => switch (lineId) {
    'l1' => entries[0],
    'l2' => entries[2],
    _ => null,
  };
}

/// The core's plain text, with contents for chapter 1: the home shows
/// whatever contents the app's layout gives it.
class _ContentsLayout extends PlainTextLayout {
  const _ContentsLayout();

  @override
  ChapterContents contentsOf(Chapter chapter) =>
      identical(chapter, _chapters['chapter_01'])
      ? const _Chapter1Contents()
      : ChapterContents.none;
}

class _Source implements TextSource {
  /// What there is for chapter 2, which has no classes.
  Future<ChapterAlignments?> Function() chapter2 = () async => null;
  bool chapter1HasClasses = true;

  @override
  Future<List<String>> chapterKeys() async => _chapters.keys.toList();

  @override
  Future<Chapter> chapter(String key) async => _chapters[key]!;

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async =>
      key != 'chapter_01'
      ? chapter2()
      : !chapter1HasClasses
      ? null
      : ChapterAlignments(
          chapter: key,
          lectures: [
            for (final id in ['a', 'b'])
              ChapterAlignmentsLecture(
                id: id,
                url: 'u/$id',
                title: 'Class $id',
                seriesId: '0',
                series: 'Rabbi W',
                part: '',
                durationSeconds: 100,
                alignment: '',
              ),
          ],
          lines: const [],
        );
}

class _Playback extends PlaybackNotifier {
  _Playback(this.initial);
  final PlaybackState initial;

  @override
  PlaybackState build() => initial;
}

class _Followed extends FollowedChapter {
  _Followed(this.initial);
  final String? initial;

  @override
  String? build() => initial;
}

void main() {
  late List<String> visited;

  Future<void> pump(
    WidgetTester tester, {
    ReadingPlace? lastRead,
    PlaybackState playback = const PlaybackState(),
    String? followed,
    TextLayout layout = const _ContentsLayout(),
    _Source? source,
    List<Override> overrides = const [],
  }) async {
    visited = [];
    final settings = MemoryTextSettingsStore();
    await settings.write(TextSettings(lastRead: lastRead));
    final router = GoRouter(
      initialLocation: '/text',
      routes: [
        GoRoute(
          path: '/text',
          builder: (_, _) => const Scaffold(body: TextHomePage()),
          routes: [
            GoRoute(
              path: ':key',
              builder: (_, state) {
                visited.add(state.uri.toString());
                return const SizedBox();
              },
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userStateDataSourceProvider.overrideWithValue(
            FakeUserStateDataSource(),
          ),
          textSourceProvider.overrideWithValue(source ?? _Source()),
          textSettingsStoreProvider.overrideWithValue(settings),
          textLayoutProvider.overrideWithValue(layout),
          playbackProvider.overrideWith(() => _Playback(playback)),
          followedChapterProvider.overrideWith(() => _Followed(followed)),
          ...overrides,
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists chapters with summaries and a classes indicator', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Continue reading'), findsNothing);
    expect(find.text('פתיחה · בינה'), findsOneWidget);
    // An unlabelled chapter shows its opening words.
    expect(find.text('פתח דברי הפרק השני'), findsOneWidget);
    // Two classes on chapter 1, none on chapter 2.
    expect(find.byIcon(Icons.headphones_outlined), findsOneWidget);
    expect(find.byTooltip('2 classes: Rabbi W'), findsOneWidget);

    await tester.tap(find.text('פתח דברי הפרק השני'));
    await tester.pumpAndSettle();
    expect(visited, ['/text/chapter_02']);
  });

  group('a chapter without classes', () {
    Color? colorOf(WidgetTester tester, String text) => tester
        .widget<RichText>(
          find.descendant(
            // Its mark comes after the "2" of chapter 1's classes.
            of: find.text(text).last,
            matching: find.byType(RichText),
            matchRoot: true,
          ),
        )
        .text
        .style
        ?.color;

    bool isQuiet(WidgetTester tester) {
      final scheme = Theme.of(tester.element(find.text('פתיחה · בינה')))
          .colorScheme;
      final quiet =
          colorOf(tester, 'פתח דברי הפרק השני') == scheme.onSurfaceVariant;
      expect(colorOf(tester, '2') == scheme.onSurfaceVariant, quiet);
      expect(
        find.bySemanticsLabel(RegExp('^Chapter 2, no classes')),
        quiet ? findsOneWidget : findsNothing,
      );
      // The one with classes never is.
      expect(colorOf(tester, 'פתיחה · בינה'), scheme.onSurface);
      return quiet;
    }

    testWidgets('is quieter, and says so', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester);
      expect(isQuiet(tester), isTrue);
      expect(find.bySemanticsLabel(RegExp('no classes')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('is not while that is not known', (tester) async {
      final semantics = tester.ensureSemantics();
      final loading = Completer<ChapterAlignments?>();
      await pump(tester, source: _Source()..chapter2 = () => loading.future);
      expect(isQuiet(tester), isFalse);
      loading.complete(null);
      await tester.pumpAndSettle();
      expect(isQuiet(tester), isTrue);
      semantics.dispose();
    });

    testWidgets('is not when its classes fail to load', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        source: _Source()..chapter2 = () async => throw StateError('offline'),
      );
      expect(isQuiet(tester), isFalse);
      semantics.dispose();
    });

    testWidgets('is not when the app knows of one on it', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        overrides: [
          chapterHasUnalignedClassProvider.overrideWithValue(
            (key) => key == 'chapter_02',
          ),
        ],
      );
      expect(isQuiet(tester), isFalse);
      semantics.dispose();
    });

    testWidgets('is not in a book without any classes', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, source: _Source()..chapter1HasClasses = false);
      expect(isQuiet(tester), isFalse);
      semantics.dispose();
    });
  });

  testWidgets('expands a chapter outline and opens a section', (tester) async {
    await pump(tester);
    expect(find.text('אורך'), findsNothing);
    // Only chapter 1 has labelled sections.
    expect(find.byTooltip('Show sections'), findsOneWidget);
    await tester.tap(find.byTooltip('Show sections'));
    await tester.pumpAndSettle();
    expect(find.text('אורך'), findsOneWidget);
    expect(find.text('2.1'), findsOneWidget);

    await tester.tap(find.text('אורך'));
    await tester.pumpAndSettle();
    expect(visited, ['/text/chapter_01?line=l2']);
  });

  testWidgets('the core\'s plain layout: opening words, no outline', (
    tester,
  ) async {
    await pump(
      tester,
      layout: const PlainTextLayout(),
      lastRead: const ReadingPlace('chapter_01', 'l2'),
    );
    expect(find.text('שורה ראשונה של הפרק'), findsOneWidget);
    expect(find.byTooltip('Show sections'), findsNothing);
    expect(find.text('Chapter 1'), findsOneWidget);
    expect(find.text('שורה שניה'), findsOneWidget);
  });

  testWidgets('continue card shows the place and opens it', (tester) async {
    await pump(tester, lastRead: const ReadingPlace('chapter_01', 'l2'));
    expect(find.text('Continue reading'), findsOneWidget);
    expect(find.text('Chapter 1'), findsOneWidget);
    expect(find.text('2.1  אורך'), findsOneWidget);
    expect(find.text('שורה שניה'), findsOneWidget);

    await tester.tap(find.text('Continue reading'));
    await tester.pumpAndSettle();
    expect(visited, ['/text/chapter_01?line=l2']);
  });

  testWidgets('continue card fits a small phone with large text', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 800)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pump(tester, lastRead: const ReadingPlace('chapter_01', 'l2'));
    expect(find.text('2.1  אורך'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("chapters go by the app's names and marks", (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      lastRead: const ReadingPlace('chapter_01', 'l2'),
      overrides: [
        chapterNameProvider.overrideWithValue(
          (key, i) => i == 0 ? 'Foreword' : 'Perek $i',
        ),
        chapterMarkProvider.overrideWithValue((key, i) => i == 0 ? '–' : '$i'),
      ],
    );
    expect(find.text('Foreword'), findsOneWidget);
    expect(find.text('–'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Perek 1')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('continue card with a line the chapter lost opens its start', (
    tester,
  ) async {
    await pump(tester, lastRead: const ReadingPlace('chapter_02', 'gone'));
    expect(find.text('Chapter 2'), findsOneWidget);
    await tester.tap(find.text('Continue reading'));
    await tester.pumpAndSettle();
    expect(visited, ['/text/chapter_02']);
  });

  testWidgets('listening card names a chapter the class reads', (tester) async {
    await pump(
      tester,
      playback: const PlaybackState(
        currentLecture: Lecture(
          id: 'a',
          title: 'Class a',
          durationSeconds: 100,
          representations: [],
        ),
        isPlaying: true,
      ),
      // Followed in chapter 2 earlier, but class a only reads chapter 1.
      followed: 'chapter_02',
    );
    expect(find.text('Listening'), findsOneWidget);
    expect(find.text('Chapter 1'), findsOneWidget);
    expect(find.text('Class a'), findsOneWidget);
    await tester.tap(find.text('Class a'));
    await tester.pumpAndSettle();
    expect(visited, ['/text/chapter_01']);
  });
}
