import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:app_shell/lecture_page_plugin.dart';
import 'package:data_mock/data_mock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show MiniPlayer, TestKeys;

import 'support/shell_harness.dart';

/// The class page's slot: an app's plugins add tabs under the player.

/// Whether the notes have arrived (a plugin's own data source).
final _notesReady = NotifierProvider<_Ready, bool>(_Ready.new);

class _Ready extends Notifier<bool> {
  @override
  bool build() => true;

  void set(bool value) => state = value;
}

/// Two tabs, for class lec1 only: a long list with a time to play from, and
/// the player's position.
class _Notes extends LecturePagePlugin {
  _Notes();

  LecturePageScope? scope;
  int builds = 0;

  @override
  List<LectureTab> tabs(WidgetRef ref, LecturePageScope scope) {
    if (scope.lecture.id != 'lec1' || !ref.watch(_notesReady)) return const [];
    this.scope = scope;
    return [
      LectureTab(
        id: 'chapters',
        label: 'Chapters',
        slivers: (context) {
          builds++;
          return [
            SliverList.builder(
              itemCount: 60,
              itemBuilder: (context, i) => ListTile(
                title: Text('Chapter $i'),
                onTap: () => scope.playFrom(Duration(minutes: i)),
              ),
            ),
          ];
        },
      ),
      LectureTab(
        id: 'now',
        label: 'Now',
        slivers: (context) => [
          SliverToBoxAdapter(
            child: ValueListenableBuilder(
              valueListenable: scope.position,
              builder: (context, at, _) => Text('at ${at?.inSeconds}'),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 2000)),
        ],
      ),
    ];
  }
}

class _Other extends LecturePagePlugin {
  const _Other();

  @override
  List<LectureTab> tabs(WidgetRef ref, LecturePageScope scope) => [
    LectureTab(
      id: 'other',
      label: 'Other',
      slivers: (_) => const [SliverToBoxAdapter(child: Text('other content'))],
    ),
  ];
}

/// A button to a page of the app's own.
class _Link extends LecturePagePlugin {
  _Link();

  int opened = 0;

  @override
  List<LectureLink> links(WidgetRef ref, LecturePageScope scope) => [
    LectureLink(
      label: 'Open the text',
      icon: Icons.menu_book_outlined,
      location: '/text/one',
      onOpen: () => opened++,
    ),
  ];
}

class _App {
  final player = FakeAudioPlayerPort();
  late final ProviderContainer container;
  late final GoRouter router;

  Future<void> pump(
    WidgetTester tester, {
    required List<LecturePagePlugin> plugins,
    String lectureId = 'lec1',
    double width = 430,
  }) async {
    phoneView(tester, width: width);
    final downloads = FakeDownloadService();
    container = ProviderContainer(
      overrides: [
        contentDataSourceProvider.overrideWithValue(MockContentDataSource()),
        userStateDataSourceProvider.overrideWithValue(
          FakeUserStateDataSource(),
        ),
        audioPlayerPortProvider.overrideWithValue(player),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        downloadServiceProvider.overrideWithValue(downloads),
        allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
        downloadsSupportedProvider.overrideWithValue(true),
        libraryConfigProvider.overrideWithValue(
          LibraryConfig(
            lecturePagePlugins: plugins,
            underMiniPlayer: (_) => const Text('an offer'),
            tabs: [
              LibraryTab(
                name: 'text',
                label: (_) => 'Text',
                icon: Icons.menu_book_outlined,
                selectedIcon: Icons.menu_book,
                route: GoRoute(
                  path: '/text',
                  builder: (_, _) => const Text('the contents'),
                  routes: [
                    GoRoute(
                      path: 'one',
                      builder: (_, _) => const Text('the text itself'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await settle(tester);
    router.go(LibraryPaths.lecture(lectureId));
    await settle(tester);
  }

  PlaybackState get playback => container.read(playbackProvider);
}

final _playButton = find.byKey(TestKeys.playPause).hitTestable();
final _miniPlayer = find.byType(MiniPlayer);

Future<void> _drag(WidgetTester tester, double dy) async {
  await tester.drag(find.byType(CustomScrollView).last, Offset(0, dy));
  await settle(tester);
}

void main() {
  testWidgets('a class no plugin has anything for has no tabs', (tester) async {
    await _App().pump(tester, plugins: [_Notes()], lectureId: 'lec2');
    expect(find.byType(TabBar), findsNothing);
    expect(_playButton, findsOneWidget);
  });

  testWidgets("a link jumps to the app's tab, which leaves the class open", (
    tester,
  ) async {
    final app = _App();
    final link = _Link();
    await app.pump(tester, plugins: [link]);
    expect(find.byType(TabBar), findsNothing);
    expect(link.opened, 0);
    await tester.tap(_playButton);
    await settle(tester);
    await tester.tap(find.text('Open the text'));
    await settle(tester);
    expect(find.text('the text itself'), findsOneWidget);
    expect(link.opened, 1);
    // What the app attaches to the mini player comes with it.
    expect(find.text('an offer'), findsOneWidget);

    // Back in the app's tab goes to its first page, then to the class.
    app.router.pop();
    await settle(tester);
    expect(find.text('the contents'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(app.router.state.uri.path, '/lecture/lec1');

    // The mini player goes to the class from there too.
    await tester.tap(find.text('Text'));
    await settle(tester);
    expect(find.text('the contents'), findsOneWidget);
    await tester.tap(
      find.descendant(of: _miniPlayer, matching: find.text('In the Beginning')),
    );
    await settle(tester);
    expect(find.text('the contents'), findsNothing);
    expect(app.router.state.uri.path, '/lecture/lec1');
    expect(currentTabCanPop(app.router), isTrue);
    app.router.pop();
    await settle(tester);
    expect(currentTabCanPop(app.router), isFalse);
  });

  testWidgets('tabs come from every plugin, in order', (tester) async {
    await _App().pump(tester, plugins: [_Notes(), const _Other()]);
    await _drag(tester, -200); // the tabs and their content into view
    expect(tester.widgetList<Tab>(find.byType(Tab)).map((t) => t.text), [
      'Chapters',
      'Now',
      'Other',
    ]);
    await tester.tap(find.byKey(TestKeys.lectureTab('other')));
    await settle(tester);
    expect(find.text('other content'), findsOneWidget);
    expect(find.text('Chapter 0'), findsNothing);
  });

  testWidgets('tabs appear when their data does; the chosen one stays', (
    tester,
  ) async {
    final app = _App();
    await app.pump(tester, plugins: [_Notes(), const _Other()]);
    await _drag(tester, -200); // the tab's content into view
    await tester.tap(find.byKey(TestKeys.lectureTab('other')));
    await settle(tester);
    app.container.read(_notesReady.notifier).set(false);
    await settle(tester);
    expect(find.byType(Tab), findsOneWidget);
    expect(find.text('other content'), findsOneWidget);
    app.container.read(_notesReady.notifier).set(true);
    await settle(tester);
    expect(find.byType(Tab), findsNWidgets(3));
    expect(find.text('other content'), findsOneWidget);
  });

  testWidgets('playFrom loads the class at the time, then seeks within it', (
    tester,
  ) async {
    final app = _App();
    final notes = _Notes();
    await app.pump(tester, plugins: [notes]);
    expect(notes.scope!.position.value, isNull);

    notes.scope!.playFrom(const Duration(minutes: 3));
    await settle(tester);
    expect(app.playback.currentLecture?.id, 'lec1');
    expect(app.player.seekCalls, [const Duration(minutes: 3)]);
    expect(app.player.setSourceCalls, hasLength(1));

    notes.scope!.playFrom(const Duration(minutes: 5));
    await settle(tester);
    expect(app.player.seekCalls.last, const Duration(minutes: 5));
    expect(app.player.setSourceCalls, hasLength(1));
  });

  testWidgets('the position follows the player without rebuilding the tab', (
    tester,
  ) async {
    final app = _App();
    final notes = _Notes();
    await app.pump(tester, plugins: [notes]);
    notes.scope!.playFrom(Duration.zero);
    await settle(tester);
    final builds = notes.builds;
    for (final s in [1, 2, 3]) {
      app.player.emitPosition(Duration(seconds: s));
      await tester.pump();
    }
    expect(notes.scope!.position.value, const Duration(seconds: 3));
    expect(notes.builds, builds);
  });

  testWidgets('the mini player stands in while the player is scrolled away', (
    tester,
  ) async {
    final app = _App();
    final notes = _Notes();
    await app.pump(tester, plugins: [notes]);
    notes.scope!.playFrom(Duration.zero);
    await settle(tester);
    expect(_miniPlayer, findsNothing);
    expect(find.text('an offer'), findsNothing);

    await _drag(tester, -700);
    expect(find.byKey(TestKeys.lectureTabs).hitTestable(), findsOneWidget);
    expect(_miniPlayer, findsOneWidget);

    // A tap brings the page's player back, rather than opening it again.
    await tester.tap(
      find.descendant(of: _miniPlayer, matching: find.text('In the Beginning')),
    );
    await settle(tester);
    expect(_playButton, findsOneWidget);
    expect(_miniPlayer, findsNothing);
    expect(app.router.state.uri.path, '/lecture/lec1');
  });

  testWidgets('leaving a scrolled page leaves nothing behind', (tester) async {
    final app = _App();
    final notes = _Notes();
    await app.pump(tester, plugins: [notes]);
    notes.scope!.playFrom(Duration.zero);
    await settle(tester);
    await _drag(tester, -700);
    expect(app.container.read(hiddenPlayersProvider), hasLength(1));
    app.router.go('/');
    await settle(tester);
    expect(app.container.read(hiddenPlayersProvider), isEmpty);
    expect(_miniPlayer, findsOneWidget);
  });

  testWidgets('another tab opens at its start, under the pinned bar', (
    tester,
  ) async {
    await _App().pump(tester, plugins: [_Notes()]);
    await _drag(tester, -2000);
    expect(find.text('Chapter 0'), findsNothing);
    await tester.tap(find.byKey(TestKeys.lectureTab('now')));
    await settle(tester);
    expect(find.text('at null').hitTestable(), findsOneWidget);
  });

  testWidgets('wide: the tabs sit beside the player, which stays put', (
    tester,
  ) async {
    await _App().pump(tester, plugins: [_Notes()], width: 1200);
    final player = tester.getRect(find.byKey(TestKeys.playPause));
    final tabs = tester.getRect(find.byKey(TestKeys.lectureTabs));
    expect(tabs.left, greaterThan(player.right));
    await _drag(tester, -1500);
    expect(find.text('Chapter 0'), findsNothing);
    expect(tester.getRect(find.byKey(TestKeys.playPause)), player);
  });
}
