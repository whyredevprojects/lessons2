import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import 'package:app_shell/src/pages/settings_page.dart';

import 'support/shell_harness.dart';

/// The menu, Settings and the filter of the classes' languages.

class _App {
  _App({
    this.config = const LibraryConfig(
      title: 'Test library',
      classLanguages: ClassLanguages({'en': 1, 'he': 2, 'yi': 1234}),
      appBarActions: [LanguageFilterButton()],
    ),
    this.reading = const [],
    String start = 'home',
    Iterable<DownloadedLecture> downloads = const [],
  }) : userState = FakeUserStateDataSource(
         settings: AppSettings(startDestination: start),
       ),
       downloads = FakeDownloadService(initial: downloads);

  final LibraryConfig config;
  final List<SettingsRow> reading;
  final FakeUserStateDataSource userState;
  final languages = MemoryLanguageFilterStore();
  final FakeDownloadService downloads;
  late final GoRouter router;

  Future<void> pump(WidgetTester tester, {double width = 430}) async {
    phoneView(tester, width: width);
    final container = ProviderContainer(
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
        libraryConfigProvider.overrideWithValue(config),
        languageFilterStoreProvider.overrideWithValue(languages),
        readingSettingsProvider.overrideWithValue(reading),
      ],
    );
    addTearDown(container.dispose);
    router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
            locale: ref.watch(interfaceLanguageProvider).locale,
            supportedLocales: [
              for (final l in InterfaceLanguage.values) l.locale,
            ],
            localizationsDelegates: interfaceDelegates,
            routerConfig: router,
          ),
        ),
      ),
    );
    await settle(tester);
  }

  String get location => router.state.uri.path;
}

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(key));
  await settle(tester);
}

void main() {
  testWidgets('the interface changes language at once, and direction', (
    tester,
  ) async {
    final app = _App();
    await app.pump(tester);
    TextDirection direction() =>
        Directionality.of(tester.element(find.byType(SettingsPage)));
    await _tap(tester, TestKeys.menuButton);
    await _tap(tester, TestKeys.menuSettings);
    expect(find.text('Autoplay'), findsOneWidget);
    expect(direction(), TextDirection.ltr);

    await _tap(tester, TestKeys.settingsLanguage('he'));
    expect(app.userState.appSettings.language, 'he');
    expect(find.text('ניגון רצוף'), findsOneWidget);
    expect(find.text('Autoplay'), findsNothing);
    expect(direction(), TextDirection.rtl);
    // The page under it, whose place is kept.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(app.location, '/');
    expect(find.text('מועדפים'), findsWidgets);

    await _tap(tester, TestKeys.menuButton);
    await _tap(tester, TestKeys.menuSettings);
    await _tap(tester, TestKeys.settingsLanguage('system'));
    expect(find.text('Autoplay'), findsOneWidget);
  });

  testWidgets("the classes' languages are another choice, in the app bar and "
      'in Settings', (tester) async {
    final app = _App();
    await app.pump(tester);
    await _tap(tester, TestKeys.languageFilter);
    expect(find.text('1,234 classes'), findsOneWidget);
    await _tap(tester, TestKeys.classLanguage('he'));
    expect(app.languages.read(), ['en', 'yi']);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('English + Yiddish'), findsOneWidget);

    await _tap(tester, TestKeys.menuButton);
    await _tap(tester, TestKeys.menuSettings);
    await _tap(tester, TestKeys.classLanguage('en'));
    expect(app.languages.read(), ['yi']);
    // The last one stays on.
    expect(find.textContaining('At least one stays on'), findsOneWidget);
    await _tap(tester, TestKeys.classLanguage('yi'));
    expect(app.languages.read(), ['yi']);
    expect(app.userState.appSettings.language, 'system');
  });

  testWidgets('system Back closes the menu and nothing else', (tester) async {
    final app = _App();
    await app.pump(tester);
    await _tap(tester, TestKeys.navFavorites);
    await _tap(tester, TestKeys.menuButton);
    expect(find.byType(Drawer), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(Drawer), findsNothing);
    expect(app.location, '/favorites');
  });

  group('slim navigation', () {
    final config = LibraryConfig(
      slimNavigation: true,
      tabs: [
        LibraryTab(
          name: 'other',
          label: (_) => 'Other',
          icon: Icons.book,
          selectedIcon: Icons.book,
          route: GoRoute(path: '/other', builder: (_, _) => const SizedBox()),
        ),
      ],
    );

    for (final width in const [390.0, 1000.0]) {
      testWidgets('Favorites and Downloads are in the menu, on every page, '
          'at $width', (tester) async {
        final app = _App(config: config);
        await app.pump(tester, width: width);
        expect(find.byKey(TestKeys.navFavorites), findsNothing);
        expect(find.byKey(TestKeys.downloadsAction), findsNothing);
        app.router.push('/lecture/lec1').ignore();
        await settle(tester);
        await _tap(tester, TestKeys.menuButton);
        await _tap(tester, TestKeys.menuFavorites);
        expect(app.location, '/favorites');
        await _tap(tester, TestKeys.menuButton);
        await _tap(tester, TestKeys.menuDownloads);
        expect(app.location, '/downloads');
        await tester.binding.handlePopRoute();
        await settle(tester);
        await _tap(tester, TestKeys.appBarBack);
        expect(app.location, '/lecture/lec1');
      });
    }

    testWidgets('a link to Favorites still opens them', (tester) async {
      final app = _App(config: config);
      await app.pump(tester);
      app.router.go('/favorites');
      await settle(tester);
      expect(find.byKey(TestKeys.page('favorites')), findsOneWidget);
      await _tap(tester, TestKeys.appBarBack);
      expect(app.location, '/');
    });

    testWidgets('who starts on Favorites still does', (tester) async {
      final app = _App(config: config, start: 'favorites');
      await app.pump(tester);
      expect(app.location, '/favorites');
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(app.location, '/');
    });

    testWidgets('the menu counts the downloads that run', (tester) async {
      final app = _App(
        config: config,
        downloads: [record('lec1', inProgress: true)],
      );
      await app.pump(tester);
      expect(
        find.descendant(
          of: find.byKey(TestKeys.menuButton),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      await _tap(tester, TestKeys.menuButton);
      expect(
        find.descendant(
          of: find.byKey(TestKeys.menuDownloads),
          matching: find.textContaining('1'),
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('Settings, from the menu: autoplay, automatic downloads', (
    tester,
  ) async {
    final app = _App();
    await app.pump(tester);
    await _tap(tester, TestKeys.menuButton);
    await _tap(tester, TestKeys.menuSettings);
    expect(app.location, '/settings');

    await _tap(tester, TestKeys.settingsAutoplay);
    expect(app.userState.appSettings.autoplayNext, isFalse);

    await _tap(tester, TestKeys.autoDownloadsEntry);
    expect(find.byKey(TestKeys.page('autoDownloads')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(app.location, '/settings');
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(app.location, '/');
  });

  testWidgets('what helps read the text is a section, when there is any', (
    tester,
  ) async {
    final offered = StateProvider((ref) => false);
    final app = _App(
      reading: [(_, ref) => ref.watch(offered) ? const Text('a row') : null],
    );
    await app.pump(tester);
    app.router.go('/settings');
    await settle(tester);
    expect(find.text('Reading'), findsNothing);
    ProviderScope.containerOf(tester.element(find.byType(SettingsPage)))
            .read(offered.notifier)
            .state =
        true;
    await settle(tester);
    expect(find.text('Reading'), findsOneWidget);
    expect(find.text('a row'), findsOneWidget);
  });

  testWidgets('the menu opens Downloads, and About when the app has one', (
    tester,
  ) async {
    var abouts = 0;
    final app = _App(config: LibraryConfig(onAbout: (_) => abouts++));
    await app.pump(tester);
    await _tap(tester, TestKeys.menuButton);
    await _tap(tester, TestKeys.menuAbout);
    expect(abouts, 1);
    await _tap(tester, TestKeys.menuButton);
    await _tap(tester, TestKeys.menuDownloads);
    expect(app.location, '/downloads');
  });

  testWidgets('the menu opens on a wide window too', (tester) async {
    await _App().pump(tester, width: 1100);
    await _tap(tester, TestKeys.menuButton);
    expect(find.byKey(TestKeys.menuSettings), findsOneWidget);
  });

  testWidgets('the old downloads settings link still works', (tester) async {
    final app = _App();
    await app.pump(tester);
    app.router.go('/settings/downloads');
    await settle(tester);
    expect(app.location, '/downloads');
  });

  testWidgets('by default there is no title or header change', (tester) async {
    await _App(config: const LibraryConfig()).pump(tester);
    expect(find.text('Lectures'), findsOneWidget);
  });

  testWidgets("the app's own buttons are in the app bar of every page", (
    tester,
  ) async {
    final app = _App(
      config: const LibraryConfig(appBarActions: [Text('filter')]),
    );
    await app.pump(tester);
    expect(find.text('filter'), findsOneWidget);
    app.router.go(LibraryPaths.lecture('lec1'));
    await settle(tester);
    expect(find.text('filter'), findsOneWidget);
  });
}
