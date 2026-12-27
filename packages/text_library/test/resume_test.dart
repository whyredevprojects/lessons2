import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_library/text_library.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_testing.dart';

ContentsChapter _chapter(String key, int number) =>
    ContentsChapter(key: key, name: 'Chapter $number', number: number);

final _library = TextLibrary([
  ContentsNode(
    id: 'tanya',
    name: 'Tanya',
    nodes: [
      ContentsNode(
        id: 'likkutei',
        name: 'Likkutei Amarim',
        chapters: [_chapter('t1', 1), _chapter('t2', 2)],
      ),
      ContentsNode(
        id: 'igeres',
        name: 'Igeres',
        chapters: [_chapter('i1', 1), _chapter('i2', 2)],
      ),
    ],
  ),
  ContentsNode(
    id: 'ohr',
    name: 'Torah Ohr',
    chapters: [_chapter('o1', 1), _chapter('o2', 2)],
  ),
]);

/// Which class reads which chapter's line, from when (in seconds). "both"
/// goes from one chapter into the next.
const _readings = {
  't1': {'both': 10.0, 'one': 5.0},
  't2': {'both': 500.0},
  'o1': {'ohr': 20.0},
};

class _Source extends FakeTextSource {
  _Source()
    : super(
        text: const [
          TextNode(
            children: [
              TextLine(id: 'l1', text: 'שמע ישראל'),
              TextLine(id: 'l2', text: 'ואהבת'),
            ],
          ),
        ],
        keys: _library.chapterKeys,
      );

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async {
    final here = _readings[key];
    if (here == null) return null;
    return ChapterAlignments(
      chapter: key,
      lectures: [
        for (final id in here.keys)
          ChapterAlignmentsLecture(
            id: id,
            url: 'u/$id',
            title: id,
            seriesId: '0',
            series: 'Rabbi W',
            part: '',
            durationSeconds: 1000,
            alignment: '',
          ),
      ],
      lines: [
        ChapterAlignmentsLine(
          lineId: 'l2',
          refs: [
            for (final (i, at) in here.values.indexed)
              ChapterAlignmentsRef(
                lecture: i,
                startSeconds: at,
                endSeconds: at + 100,
                confidence: 1,
              ),
          ],
        ),
      ],
    );
  }
}

RecentItem _recent(String id, int hoursAgo) => RecentItem.of(
  target: UserTarget.lecture(id),
  title: 'Class $id',
  playedAt: DateTime.now().subtract(Duration(hours: hoursAgo)),
);

void main() {
  late GoRouter router;
  late ProviderContainer container;

  Future<void> pump(
    WidgetTester tester, {
    List<ReadingPlace> read = const [],
    FakeUserStateDataSource? user,
    String at = TextRoutes.home,
    Size size = const Size(400, 900),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = MemoryTextSettingsStore();
    router = GoRouter(
      initialLocation: at,
      routes: [
        ShellRoute(
          builder: (_, _, child) => Scaffold(body: child),
          routes: [libraryRoute()],
        ),
      ],
    );
    addTearDown(router.dispose);
    final downloads = FakeDownloadService();
    container = ProviderContainer(
      overrides: [
        ...textReaderOverrides(source: _Source(), settings: settings),
        ...textLibraryOverrides(_library),
        contentDataSourceProvider.overrideWithValue(FakeContent()),
        playbackProvider.overrideWith(FakeReaderPlayback.new),
        userStateDataSourceProvider.overrideWithValue(
          user ?? FakeUserStateDataSource(),
        ),
        downloadServiceProvider.overrideWithValue(downloads),
        allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
      ],
    );
    addTearDown(container.dispose);
    for (final place in read) {
      await container.read(textSettingsProvider.notifier).setLastRead(place);
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  const read = [
    ReadingPlace('t1', 'l2'),
    ReadingPlace('i1', 'l1'),
    ReadingPlace('o1', 'l1'),
  ];

  /// 'ohr' last, before it 'both' (stopped in its second chapter), and
  /// 'one', heard to its end.
  FakeUserStateDataSource listened() =>
      FakeUserStateDataSource(
          recents: [
            _recent('ohr', 1),
            _recent('one', 2),
            _recent('both', 3),
            _recent('elsewhere', 4),
          ],
          completions: [
            CompletionItem(lectureId: 'one', completedAt: DateTime(2026)),
          ],
        )
        ..savePosition(
          'ohr',
          const Duration(seconds: 30),
          duration: const Duration(seconds: 1000),
        )
        ..savePosition(
          'both',
          const Duration(seconds: 550),
          duration: const Duration(seconds: 1000),
        );

  testWidgets('More lists the chapters read, the latest first', (tester) async {
    await pump(tester, read: read);
    expect(find.text('Torah Ohr · Chapter 1'), findsOneWidget);
    await tap(tester, find.text('More'));
    expect(find.text('Recently read'), findsOneWidget);
    final names = tester
        .widgetList<ListTile>(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(ListTile),
          ),
        )
        .map((t) => (t.title! as Text).data);
    expect(names, [
      'Torah Ohr · Chapter 1',
      'Igeres · Chapter 1',
      'Likkutei Amarim · Chapter 1',
    ]);
    // A part's name doesn't say the book; the book's own does.
    expect(find.text('Tanya · Just now'), findsNWidgets(2));
    expect(find.text('Just now'), findsOneWidget);

    await tap(tester, find.text('Likkutei Amarim · Chapter 1'));
    expect(find.byType(BottomSheet), findsNothing);
    expect(router.state.uri.toString(), '/text/t1?line=l2');
  });

  testWidgets('one chapter read has no More', (tester) async {
    await pump(tester, read: read.take(1).toList());
    expect(find.text('Continue reading'), findsOneWidget);
    expect(find.text('More'), findsNothing);
  });

  testWidgets('a part continues what was read in it, and Back returns to it', (
    tester,
  ) async {
    await pump(tester, read: read, at: contentsLocation('tanya'));
    expect(find.text('Igeres · Chapter 1'), findsOneWidget);
    await tap(tester, find.text('More'));
    expect(find.text('Recently read in Tanya'), findsOneWidget);
    expect(find.text('Torah Ohr · Chapter 1'), findsNothing);
    await tap(tester, find.text('Likkutei Amarim · Chapter 1'));
    router.pop();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, contentsLocation('tanya'));

    router.go(contentsLocation('likkutei'));
    await tester.pumpAndSettle();
    expect(find.text('Likkutei Amarim · Chapter 1'), findsOneWidget);
    expect(find.text('More'), findsNothing);
  });

  testWidgets('continue listening is the last class not finished', (
    tester,
  ) async {
    await pump(tester, user: listened());
    expect(
      find.text('Continue listening · Torah Ohr · Chapter 1'),
      findsOneWidget,
    );
    await tap(tester, find.text('More'));
    expect(find.text('Recently listened'), findsOneWidget);
    expect(find.text('Class elsewhere'), findsNothing);
    expect(find.textContaining('Finished'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNWidgets(2));
  });

  testWidgets('a part continues its own class where it stopped, paused', (
    tester,
  ) async {
    await pump(tester, user: listened(), at: contentsLocation('tanya'));
    // The finished class came later, but there is nothing in it to continue.
    expect(
      find.text('Continue listening · Likkutei Amarim · Chapter 2'),
      findsOneWidget,
    );
    await tap(tester, find.text('Class both'));
    expect(router.state.uri.toString(), '/text/t2?line=l2');
    final playback = container.read(playbackProvider);
    expect(playback.currentLecture?.id, 'both');
    expect(playback.isPlaying, isFalse);
  });

  testWidgets('a class loaded elsewhere is not a part\'s', (tester) async {
    await pump(tester, user: listened(), at: contentsLocation('tanya'));
    await container
        .read(playbackProvider.notifier)
        .load(
          await container.read(contentDataSourceProvider).getLecture('ohr'),
        );
    await tester.pumpAndSettle();
    expect(find.textContaining('Continue listening'), findsOneWidget);
    router.go(contentsLocation('ohr'));
    await tester.pumpAndSettle();
    expect(find.text('Listening · Torah Ohr · Chapter 1'), findsOneWidget);
  });

  testWidgets('side by side where there is room, nothing cut off on a phone', (
    tester,
  ) async {
    await pump(
      tester,
      read: read,
      user: listened(),
      size: const Size(1000, 900),
    );
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect((top('Continue reading') - top('Class ohr')).abs(), lessThan(60));
    tester.view.physicalSize = const Size(320, 900);
    await tester.pumpAndSettle();
    expect(top('Class ohr') - top('Continue reading'), greaterThan(60));
    expect(tester.takeException(), isNull);
  });

  testWidgets('each More says what of', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      read: read,
      user: listened(),
      at: contentsLocation('tanya'),
    );
    for (final label in [
      'More recently read in Tanya',
      'More recently listened in Tanya',
    ]) {
      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      expect(node.rect.shortestSide, greaterThanOrEqualTo(48));
    }
    semantics.dispose();
  });
}
