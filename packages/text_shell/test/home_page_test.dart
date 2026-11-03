import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/pages/text_home_page.dart';
import 'package:text_shell/text_shell.dart';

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

class _Source implements TextSource {
  @override
  Future<List<String>> chapterKeys() async => _chapters.keys.toList();

  @override
  Future<Chapter> chapter(String key) async => _chapters[key]!;

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async =>
      key != 'chapter_01'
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

  @override
  Future<Outline?> outline(String lectureId) async => null;

  @override
  Future<Transcript?> transcript(String lectureId) async => null;
}

class _Settings implements TextSettingsStore {
  _Settings(this.s);
  TextSettings s;

  @override
  TextSettings read() => s;

  @override
  Future<void> write(TextSettings settings) async => s = settings;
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
  }) async {
    visited = [];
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
          textSourceProvider.overrideWithValue(_Source()),
          textSettingsStoreProvider.overrideWithValue(
            _Settings(TextSettings(lastRead: lastRead)),
          ),
          playbackProvider.overrideWith(() => _Playback(playback)),
          followedChapterProvider.overrideWith(() => _Followed(followed)),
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

  testWidgets('continue card with a line the chapter lost opens its start', (
    tester,
  ) async {
    await pump(tester, lastRead: const ReadingPlace('chapter_02', 'gone'));
    expect(find.text('Chapter 2'), findsOneWidget);
    await tester.tap(find.text('Continue reading'));
    await tester.pumpAndSettle();
    expect(visited, ['/text/chapter_02']);
  });

  testWidgets('listening card opens the followed chapter', (tester) async {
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
      followed: 'chapter_02',
    );
    expect(find.text('Listening · Chapter 2'), findsOneWidget);
    expect(find.text('Class a'), findsOneWidget);
    await tester.tap(find.text('Class a'));
    await tester.pumpAndSettle();
    expect(visited, ['/text/chapter_02']);
  });
}
