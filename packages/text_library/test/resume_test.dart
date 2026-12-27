import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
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
  ContentsNode(id: 'single', name: 'Single', chapters: [_chapter('s1', 1)]),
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

/// An app that has its alignments in the provider only.
class _NoAlignments extends _Source {
  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async => null;
}

/// The second chapter of "both" can't be read while [broken].
class _Broken extends _Source {
  bool broken = true;

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async =>
      broken && key == 't2'
      ? throw StateError('no $key')
      : super.chapterAlignments(key);
}

/// Alignments that wait for [gate].
class _Slow extends _Source {
  final gate = Completer<void>();

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async {
    if (key == 'o1') await gate.future;
    return super.chapterAlignments(key);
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
    TextSource? source,
    List<Override> overrides = const [],
    Size size = const Size(400, 900),
    InterfaceLanguage language = InterfaceLanguage.english,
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
        ...textReaderOverrides(source: source ?? _Source(), settings: settings),
        ...textLibraryOverrides((_) => _library),
        contentDataSourceProvider.overrideWithValue(FakeContent()),
        playbackProvider.overrideWith(FakeReaderPlayback.new),
        userStateDataSourceProvider.overrideWithValue(
          user ?? FakeUserStateDataSource(),
        ),
        downloadServiceProvider.overrideWithValue(downloads),
        allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
        ...overrides,
      ],
    );
    addTearDown(container.dispose);
    for (final place in read) {
      await container.read(textSettingsProvider.notifier).setLastRead(place);
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: language.locale,
          supportedLocales: [
            for (final l in InterfaceLanguage.values) l.locale,
          ],
          localizationsDelegates: interfaceDelegates,
          routerConfig: router,
        ),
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
    expect(find.text('\u2068Tanya\u2069 · Just now'), findsNWidgets(2));
    expect(find.text('Just now'), findsOneWidget);

    await tap(tester, find.text('Likkutei Amarim · Chapter 1'));
    expect(find.byType(BottomSheet), findsNothing);
    expect(router.state.uri.toString(), '/text/t1?line=l2');
  });

  testWidgets('in Hebrew the cards and the sheet are too', (tester) async {
    await pump(
      tester,
      read: read,
      user: listened(),
      at: contentsLocation('tanya'),
      language: InterfaceLanguage.hebrew,
    );
    expect(find.text('המשך קריאה'), findsOneWidget);
    expect(find.text('המשך האזנה'), findsOneWidget);
    await tap(tester, find.text('עוד').first);
    expect(find.text('נקראו לאחרונה · Tanya'), findsOneWidget);
    expect(find.text('זה עתה'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('one chapter read has no More', (tester) async {
    await pump(tester, read: read.take(1).toList());
    expect(find.text('Continue reading · Tanya'), findsOneWidget);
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
    expect(find.text('Continue listening'), findsOneWidget);
    expect(find.text('Torah Ohr · Chapter 1'), findsOneWidget);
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
    expect(find.text('Continue listening'), findsOneWidget);
    expect(find.text('Likkutei Amarim · Chapter 2'), findsOneWidget);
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
    expect(find.text('Listening'), findsOneWidget);
    expect(find.text('Torah Ohr · Chapter 1'), findsOneWidget);
  });

  Future<void> load(
    String id, {
    int at = 0,
    bool playing = false,
    bool inQueue = false,
  }) async => container
      .read(playbackProvider.notifier)
      .load(
        await container.read(contentDataSourceProvider).getLecture(id),
        startAt: Duration(seconds: at),
        startPlaying: playing,
      );

  testWidgets('a class restored in the player opens where it stopped', (
    tester,
  ) async {
    await pump(tester, user: listened());
    await load('both', at: 550);
    await tester.pumpAndSettle();
    expect(find.text('Paused · Tanya'), findsOneWidget);
    expect(find.text('Likkutei Amarim · Chapter 2'), findsOneWidget);
    await tap(tester, find.text('both'));
    expect(router.state.uri.toString(), '/text/t2?line=l2');
  });

  testWidgets('a class goes on from where the player let go of it', (
    tester,
  ) async {
    final user = listened();
    await pump(tester, user: user, at: contentsLocation('tanya'));
    await load('both');
    await tester.pumpAndSettle();
    user.savePosition('both', const Duration(seconds: 20));
    await load('ohr');
    await tester.pumpAndSettle();
    expect(find.text('Continue listening'), findsOneWidget);
    expect(find.text('Likkutei Amarim · Chapter 1'), findsOneWidget);
  });

  testWidgets('alignments the source lacks are the provider\'s', (
    tester,
  ) async {
    await pump(
      tester,
      user: listened(),
      at: contentsLocation('tanya'),
      source: _NoAlignments(),
      overrides: [
        chapterAlignmentsProvider.overrideWith(
          (ref, key) => _Source().chapterAlignments(key),
        ),
        lectureChaptersProvider.overrideWith(
          (ref) async => {
            'both': ['t1', 't2'],
          },
        ),
      ],
    );
    await tap(tester, find.text('Class both'));
    expect(router.state.uri.toString(), '/text/t2?line=l2');
  });

  testWidgets('a later choice stands over a class still looked up', (
    tester,
  ) async {
    final slow = _Slow();
    await pump(
      tester,
      user: listened(),
      source: slow,
      overrides: [
        lectureChaptersProvider.overrideWith(
          (ref) async => {
            'ohr': ['o1'],
          },
        ),
      ],
    );
    await tap(tester, find.text('Class ohr'));
    await container
        .read(textPlaybackProvider)
        .playLecture('t1', 'one', Duration.zero);
    slow.gate.complete();
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).currentLecture?.id, 'one');
    expect(router.state.uri.path, TextRoutes.home);
  });

  testWidgets('with every class finished, the last is still there', (
    tester,
  ) async {
    await pump(
      tester,
      user: FakeUserStateDataSource(
        recents: [_recent('ohr', 1), _recent('one', 2)],
        completions: [
          for (final id in ['ohr', 'one'])
            CompletionItem(lectureId: id, completedAt: DateTime(2026)),
        ],
      ),
    );
    expect(find.text('Finished'), findsOneWidget);
    expect(find.text('Class ohr'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);
  });

  testWidgets('a row does nothing once its page is gone', (tester) async {
    await pump(tester, read: read, at: contentsLocation('tanya'));
    await tap(tester, find.text('More'));
    router.go(TextRoutes.home);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Likkutei Amarim · Chapter 1'));
    expect(tester.takeException(), isNull);
    expect(router.state.uri.path, TextRoutes.home);
  });

  testWidgets('a listened row says how much was heard', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, user: listened());
    await tap(tester, find.text('More'));
    final node = tester.getSemantics(find.text('Class both'));
    expect(node.label, contains('55% heard'));
    expect(node.role, isNot(SemanticsRole.progressBar));
    semantics.dispose();
  });

  testWidgets('finished is heard to the end and not started again', (
    tester,
  ) async {
    final user = FakeUserStateDataSource(
      recents: [_recent('ohr', 1), _recent('one', 2), _recent('both', 3)],
      completions: [
        for (final id in ['ohr', 'both'])
          CompletionItem(lectureId: id, completedAt: DateTime(2026)),
      ],
    )..savePosition('ohr', const Duration(seconds: 30));
    await pump(tester, user: user);
    final classes = await container.read(recentlyListenedProvider.future);
    expect(
      {for (final c in classes) c.id: c.finished},
      {'ohr': false, 'one': false, 'both': true},
    );
  });

  testWidgets('a chapter that can\'t be read hides no other class, and is '
      'tried again', (tester) async {
    final source = _Broken();
    await pump(
      tester,
      user: listened(),
      source: source,
      overrides: [
        lectureChaptersProvider.overrideWith(
          (ref) async => {
            'ohr': ['o1'],
            'both': ['t1', 't2'],
          },
        ),
      ],
    );
    expect(find.text('Class ohr'), findsOneWidget);
    source.broken = false;
    container.invalidate(recentlyListenedProvider);
    final classes = await container.read(recentlyListenedProvider.future);
    expect(classes.last.chapterKey, 't2');
  });

  testWidgets('a class followed from the text is where it is followed', (
    tester,
  ) async {
    await pump(tester, user: listened());
    await container
        .read(textPlaybackProvider)
        .playLecture('t1', 'both', const Duration(seconds: 12));
    await tester.pumpAndSettle();
    expect(find.text('Listening · Tanya'), findsOneWidget);
    expect(find.text('Likkutei Amarim · Chapter 1'), findsOneWidget);
  });

  testWidgets('More lists ten, with how much was heard by then', (
    tester,
  ) async {
    final user = FakeUserStateDataSource(
      recents: [for (var i = 0; i < 12; i++) _recent('c$i', i)],
    );
    await pump(
      tester,
      user: user,
      size: const Size(400, 2000),
      overrides: [
        lectureChaptersProvider.overrideWith(
          (ref) async => {
            for (var i = 0; i < 12; i++) 'c$i': ['o1'],
          },
        ),
      ],
    );
    user.savePosition(
      'c1',
      const Duration(seconds: 500),
      duration: const Duration(seconds: 1000),
    );
    await tap(tester, find.text('More'));
    final sheet = find.byType(BottomSheet);
    expect(
      find.descendant(of: sheet, matching: find.byType(ListTile)),
      findsNWidgets(10),
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('a part of one chapter has no cards', (tester) async {
    await pump(
      tester,
      read: const [ReadingPlace('s1', 'l1')],
      at: contentsLocation('single'),
    );
    expect(find.text('Chapter 1'), findsNothing);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Continue reading'), findsNothing);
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
    Offset place(String text) => tester.getTopLeft(find.text(text));
    expect(place('Class ohr').dx, greaterThan(500));
    expect(place('Continue reading').dx, lessThan(500));
    tester.view.physicalSize = const Size(320, 900);
    await tester.pumpAndSettle();
    expect(place('Class ohr').dx, lessThan(100));
    expect(place('Class ohr').dy, greaterThan(place('Continue reading').dy));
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
      'More: recently read in Tanya',
      'More: recently listened in Tanya',
    ]) {
      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      expect(node.rect.shortestSide, greaterThanOrEqualTo(48));
    }
    semantics.dispose();
  });
}
