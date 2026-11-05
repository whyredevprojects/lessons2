import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import 'support/shell_harness.dart';

/// Getting around the lecture shell: drilling down pushes, so Back (the
/// system's or the app bar's) goes up one level; breadcrumbs and links from
/// other tabs jump; Back at the root of another tab goes to the start tab.

class _App {
  _App({String start = 'home'})
    : userState = FakeUserStateDataSource(
        settings: AppSettings(startDestination: start),
      );

  final FakeUserStateDataSource userState;
  final downloads = FakeDownloadService();
  late final ProviderContainer container;
  late final GoRouter router;

  /// Platform calls; leaving the app is `SystemNavigator.pop`.
  final platformCalls = <String>[];

  /// A large phone: the home page's recents header overflows a 390 wide
  /// one (a layout issue of its own).
  Future<void> pump(WidgetTester tester) async {
    phoneView(tester, width: 430);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        platformCalls.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    container = ProviderContainer(
      overrides: [
        contentDataSourceProvider.overrideWithValue(MockContentDataSource()),
        userStateDataSourceProvider.overrideWithValue(userState),
        audioPlayerPortProvider.overrideWithValue(FakeAudioPlayerPort()),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        downloadServiceProvider.overrideWithValue(downloads),
        allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
        downloadSettingsRepositoryProvider.overrideWithValue(
          FakeDownloadSettingsRepository(),
        ),
        downloadsSupportedProvider.overrideWithValue(true),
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
  }

  /// The location of the page on screen.
  String get location => router.state.uri.toString();

  /// What the platform (a browser's address bar) is told.
  String get reported => router.routeInformationProvider.value.uri.toString();

  Future<void> tap(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.tap(find.byKey(key));
    await settle(tester);
  }

  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settle(tester);
  }

  /// Home > Torah > Genesis > class lec1, by taps.
  Future<void> drill(WidgetTester tester) async {
    await tap(tester, TestKeys.topLevelTile('top_torah'));
    await tap(tester, TestKeys.navigationChildTile('nav:genesis'));
    await tap(tester, TestKeys.navigationChildTile('lecture:lec1'));
    expect(location, '/lecture/lec1');
  }
}

/// The page that is on screen (hit-testable), by its PageId name.
String _visiblePage() {
  for (final id in const [
    'home',
    'progress',
    'favorites',
    'recents',
    'navigation',
    'metaTag',
    'lecture',
    'series',
    'downloads',
  ]) {
    if (find.byKey(TestKeys.page(id)).hitTestable().evaluate().isNotEmpty) {
      return id;
    }
  }
  return 'none';
}

final _back = find.byKey(TestKeys.appBarBack);

void main() {
  group('drilling down', () {
    testWidgets('system Back goes up one level at a time, the URL '
        'following', (tester) async {
      final app = _App();
      await app.pump(tester);
      await app.drill(tester);
      expect(app.reported, '/lecture/lec1');
      expect(_visiblePage(), 'lecture');

      for (final (location, page) in [
        ('/nav/genesis', 'navigation'),
        ('/nav/torah', 'navigation'),
        ('/', 'home'),
      ]) {
        await app.systemBack(tester);
        expect(app.location, location);
        expect(app.reported, location);
        expect(_visiblePage(), page);
      }
      expect(app.platformCalls, isNot(contains('SystemNavigator.pop')));
    });

    testWidgets('into a series and its class', (tester) async {
      final app = _App();
      await app.pump(tester);
      await app.tap(tester, TestKeys.topLevelTile('top_torah'));
      await app.tap(tester, TestKeys.navigationChildTile('nav:exodus'));
      await app.tap(tester, TestKeys.navigationChildTile('series:series1'));
      await app.tap(tester, TestKeys.seriesLectureTile('lec4'));
      expect(app.location, '/lecture/lec4');

      await app.systemBack(tester);
      expect(app.location, '/series/series1');
      expect(_visiblePage(), 'series');
    });

    testWidgets('the app bar has a back button below a tab\'s root; it goes '
        'up one level', (tester) async {
      final app = _App();
      await app.pump(tester);
      expect(_back, findsNothing);

      await app.drill(tester);
      expect(_back, findsOneWidget);
      await app.tap(tester, TestKeys.appBarBack);
      expect(app.location, '/nav/genesis');
      await app.tap(tester, TestKeys.appBarBack);
      await app.tap(tester, TestKeys.appBarBack);
      expect(app.location, '/');
      expect(_visiblePage(), 'home');
      expect(_back, findsNothing);

      // Other tabs' roots have none either.
      await app.tap(tester, TestKeys.navFavorites);
      expect(_back, findsNothing);
    });

    testWidgets('a breadcrumb goes back to its page, keeping the levels '
        'above it', (tester) async {
      final app = _App();
      await app.pump(tester);
      await app.drill(tester);
      // Torah > Genesis: the Genesis crumb.
      await app.tap(tester, TestKeys.breadcrumbItem(1));
      expect(app.location, '/nav/genesis');
      expect(app.reported, '/nav/genesis');
      await app.systemBack(tester);
      expect(app.location, '/nav/torah');
      await app.systemBack(tester);
      expect(app.location, '/');
    });

    testWidgets('a breadcrumb to a page the tab never opened jumps there', (
      tester,
    ) async {
      final app = _App();
      await app.pump(tester);
      app.router.go('/lecture/lec1');
      await settle(tester);
      await app.tap(tester, TestKeys.breadcrumbItem(1));
      expect(app.location, '/nav/genesis');
      await app.systemBack(tester);
      expect(app.location, '/');
    });

    testWidgets('a recent item opens over Recents: Back returns there', (
      tester,
    ) async {
      final app = _App();
      await app.userState.recordRecent(
        const UserTarget.lecture('lec2'),
        'Recent class',
      );
      await app.pump(tester);
      await app.tap(tester, TestKeys.recentsViewAll);
      expect(app.location, '/recents');
      await app.tap(tester, TestKeys.recentsItemTile('lecture:lec2'));
      expect(app.location, '/lecture/lec2');
      await app.systemBack(tester);
      expect(app.location, '/recents');
    });
  });

  group('Back at the root of a tab', () {
    testWidgets('of another tab goes to the start tab; at the start tab it '
        'leaves the app', (tester) async {
      final app = _App();
      await app.pump(tester);
      await app.tap(tester, TestKeys.navFavorites);
      expect(app.location, '/favorites');

      await app.systemBack(tester);
      expect(app.location, '/');
      expect(_visiblePage(), 'home');
      expect(app.platformCalls, isNot(contains('SystemNavigator.pop')));

      await app.systemBack(tester);
      expect(app.platformCalls, contains('SystemNavigator.pop'));
      expect(app.location, '/');
    });

    testWidgets('the start tab is the saved start screen; going there '
        'keeps that tab\'s pages', (tester) async {
      final app = _App(start: 'progress');
      await app.pump(tester);
      expect(app.location, '/progress');
      await app.tap(tester, TestKeys.navHome);
      await app.drill(tester);

      // Back within the library first, then from its root to Progress.
      await app.systemBack(tester);
      expect(app.location, '/nav/genesis');
      await app.tap(tester, TestKeys.appBarBack);
      await app.tap(tester, TestKeys.appBarBack);
      expect(app.location, '/');
      await app.systemBack(tester);
      expect(app.location, '/progress');
      expect(app.platformCalls, isNot(contains('SystemNavigator.pop')));
    });
  });

  group('jumps from elsewhere', () {
    testWidgets('a favorite jumps to the library tab, at [home, favorite]', (
      tester,
    ) async {
      final app = _App();
      await app.userState.addFavorite(
        const UserTarget.lecture('lec2'),
        'Fav class',
      );
      await app.pump(tester);
      await app.drill(tester);
      await app.tap(tester, TestKeys.navFavorites);
      await app.tap(tester, TestKeys.favoriteItemTile('lecture:lec2'));
      expect(app.location, '/lecture/lec2');
      expect(_visiblePage(), 'lecture');
      // A jump: the library's tab is now [home, the favorite].
      await app.systemBack(tester);
      expect(app.location, '/');
    });

    testWidgets('the mini player opens the class over the current page in '
        'the library tab, and jumps to it from another tab', (tester) async {
      final app = _App();
      await app.pump(tester);
      final lecture = await MockContentDataSource().getLecture('lec2');
      await app.container.read(playbackProvider.notifier).load(lecture);
      await settle(tester);
      // Its title opens the class.
      Future<void> openPlaying() async {
        await tester.tap(
          find.descendant(
            of: find.byKey(TestKeys.miniPlayer),
            matching: find.text(lecture.title),
          ),
        );
        await settle(tester);
      }

      await app.tap(tester, TestKeys.topLevelTile('top_torah'));
      await openPlaying();
      expect(app.location, '/lecture/lec2');
      await app.systemBack(tester);
      expect(app.location, '/nav/torah');

      await app.tap(tester, TestKeys.navFavorites);
      await openPlaying();
      expect(app.location, '/lecture/lec2');
      await app.systemBack(tester);
      expect(app.location, '/');
    });
  });

  group('Downloads', () {
    testWidgets('opened from a tab, Back returns to that page', (tester) async {
      final app = _App();
      await app.pump(tester);
      await app.drill(tester);
      await app.tap(tester, TestKeys.downloadsAction);
      expect(_visiblePage(), 'downloads');
      expect(_back, findsNothing, reason: 'the shell is under the page');
      await app.systemBack(tester);
      expect(app.location, '/lecture/lec1');
      expect(_back, findsOneWidget);
    });

    testWidgets('opening it again while open does nothing', (tester) async {
      final app = _App();
      await app.pump(tester);
      await app.tap(tester, TestKeys.downloadsAction);
      openDownloads(app.router);
      await settle(tester);
      await app.systemBack(tester);
      expect(app.location, '/');
      expect(_visiblePage(), 'home');
    });

    testWidgets('reached by a link, Close goes to the shell\'s home', (
      tester,
    ) async {
      final app = _App(start: 'favorites');
      await app.pump(tester);
      app.router.go(downloadsPath);
      await settle(tester);
      await tester.tap(find.byTooltip('Close'));
      await settle(tester);
      expect(app.location, '/');
      expect(_visiblePage(), 'home');
    });
  });
}
