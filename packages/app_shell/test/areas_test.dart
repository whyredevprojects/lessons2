import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import 'support/shell_harness.dart';

/// Areas, the menu and Settings, over the mock catalog split in two areas.

TopLevelItem _tile(String tag, {bool extra = false}) => TopLevelItem(
  id: 'top_$tag',
  title: tag,
  target: TopLevelTarget.navigationTag(tag),
  extra: extra,
);

class _AreasCatalog extends MockContentDataSource {
  _AreasCatalog(this.areas);

  final List<ContentArea> areas;

  @override
  Future<HomeData> getHomeData() async => HomeData(areas: areas);
}

final _areas = [
  ContentArea(id: 'one', title: 'First', topLevelItems: [_tile('torah')]),
  ContentArea(id: 'two', title: 'Second', topLevelItems: [_tile('holidays')]),
];

class _App {
  _App({
    String? areaId,
    List<ContentArea>? areas,
    this.config = const LibraryConfig(title: 'Test library', showMenu: true),
  }) : areas = areas ?? _areas,
       userState = FakeUserStateDataSource(
         settings: AppSettings(areaId: areaId),
       );

  final List<ContentArea> areas;
  final LibraryConfig config;
  final FakeUserStateDataSource userState;
  final downloads = FakeDownloadService();
  late final GoRouter router;

  Future<void> pump(WidgetTester tester, {double width = 430}) async {
    phoneView(tester, width: width);
    final container = ProviderContainer(
      overrides: [
        contentDataSourceProvider.overrideWithValue(_AreasCatalog(areas)),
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

  String get location => router.state.uri.path;
}

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(key));
  await settle(tester);
}

final _one = find.byKey(TestKeys.topLevelTile('top_torah'));
final _two = find.byKey(TestKeys.topLevelTile('top_holidays'));

void main() {
  testWidgets('asks once for an area, then shows its tiles', (tester) async {
    final app = _App();
    await app.pump(tester);
    expect(find.byKey(TestKeys.areaChooser), findsOneWidget);
    expect(_one, findsNothing);

    await _tap(tester, TestKeys.chooserArea('two'));
    expect(find.byKey(TestKeys.areaChooser), findsNothing);
    expect(_two, findsOneWidget);
    expect(_one, findsNothing);
    expect(app.userState.appSettings.areaId, 'two');
  });

  testWidgets('a saved area opens at once; the header switches it', (
    tester,
  ) async {
    final app = _App(areaId: 'one');
    await app.pump(tester);
    expect(_one, findsOneWidget);

    await _tap(tester, TestKeys.areaSwitcher);
    await _tap(tester, TestKeys.switcherArea('two'));
    expect(_two, findsOneWidget);
    expect(app.userState.appSettings.areaId, 'two');
  });

  testWidgets('a single area shows without a question or a switcher', (
    tester,
  ) async {
    await _App(areas: [_areas.first]).pump(tester);
    expect(_one, findsOneWidget);
    expect(find.byKey(TestKeys.areaSwitcher), findsNothing);
  });

  testWidgets('a class of the other area still opens, with its trail', (
    tester,
  ) async {
    final app = _App(areaId: 'two');
    await app.pump(tester);
    app.router.go(LibraryPaths.lecture('lec1'));
    await settle(tester);
    expect(find.byKey(TestKeys.page('lecture')), findsOneWidget);
    expect(find.text('Genesis'), findsWidgets);
  });

  testWidgets('the menu switches area from a page inside the library', (
    tester,
  ) async {
    final app = _App(areaId: 'one');
    await app.pump(tester);
    // Another tab: its root has no back button, so the menu shows.
    await _tap(tester, TestKeys.navFavorites);
    await _tap(tester, TestKeys.menuButton);
    await _tap(tester, TestKeys.menuArea('two'));
    expect(app.location, '/');
    expect(_two.hitTestable(), findsOneWidget);
    expect(find.byType(Drawer), findsNothing);
  });

  testWidgets('system Back closes the menu and nothing else', (tester) async {
    final app = _App(areaId: 'one');
    await app.pump(tester);
    await _tap(tester, TestKeys.navFavorites);
    await _tap(tester, TestKeys.menuButton);
    expect(find.byType(Drawer), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(Drawer), findsNothing);
    expect(app.location, '/favorites');
  });

  testWidgets('Settings, from the menu: area, autoplay, automatic downloads', (
    tester,
  ) async {
    final app = _App(areaId: 'one');
    await app.pump(tester);
    await _tap(tester, TestKeys.menuButton);
    await _tap(tester, TestKeys.menuSettings);
    expect(app.location, '/settings');

    await _tap(tester, TestKeys.settingsArea('two'));
    expect(app.userState.appSettings.areaId, 'two');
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
    expect(_two, findsOneWidget);
  });

  testWidgets('the menu opens Downloads, and About when the app has one', (
    tester,
  ) async {
    var abouts = 0;
    final app = _App(
      areaId: 'one',
      config: LibraryConfig(showMenu: true, onAbout: (_) => abouts++),
    );
    await app.pump(tester);
    await _tap(tester, TestKeys.menuButton);
    await _tap(tester, TestKeys.menuAbout);
    expect(abouts, 1);
    await _tap(tester, TestKeys.menuButton);
    await _tap(tester, TestKeys.menuDownloads);
    expect(app.location, '/downloads');
  });

  testWidgets('the menu opens on a wide window too', (tester) async {
    await _App(areaId: 'one').pump(tester, width: 1100);
    await _tap(tester, TestKeys.menuButton);
    expect(find.byKey(TestKeys.menuArea('two')), findsOneWidget);
  });

  testWidgets('the old downloads settings link still works', (tester) async {
    final app = _App(areaId: 'one');
    await app.pump(tester);
    app.router.go('/settings/downloads');
    await settle(tester);
    expect(app.location, '/downloads');
  });

  testWidgets('More opens for the class playing only in its own area', (
    tester,
  ) async {
    final areas = [
      ContentArea(
        id: 'one',
        title: 'First',
        topLevelItems: [_tile('torah'), _tile('holidays', extra: true)],
      ),
      ContentArea(
        id: 'two',
        title: 'Second',
        topLevelItems: [_tile('torah'), _tile('archive', extra: true)],
      ),
    ];
    // Something in the archive, which only the second area lists.
    final app = _App(areaId: 'one', areas: areas);
    await app.pump(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );
    final playing = (await MockContentDataSource().getChildren(
      const UserTarget.navigationTag('archive'),
    )).whereType<LectureChild>().first.lecture;
    await container.read(playbackProvider.notifier).load(playing);
    await settle(tester);
    expect(find.byKey(TestKeys.topLevelTile('top_holidays')), findsNothing);

    await _tap(tester, TestKeys.areaSwitcher);
    await _tap(tester, TestKeys.switcherArea('two'));
    expect(find.byKey(TestKeys.topLevelTile('top_archive')), findsOneWidget);
  });

  testWidgets('by default there is no menu, title or header change', (
    tester,
  ) async {
    await _App(areaId: 'one', config: const LibraryConfig()).pump(tester);
    expect(find.byKey(TestKeys.menuButton), findsNothing);
    expect(find.text('Lectures'), findsOneWidget);
  });

  testWidgets("the app's own buttons are in the app bar of every page", (
    tester,
  ) async {
    final app = _App(
      areaId: 'one',
      config: const LibraryConfig(appBarActions: [Text('filter')]),
    );
    await app.pump(tester);
    expect(find.text('filter'), findsOneWidget);
    app.router.go(LibraryPaths.lecture('lec1'));
    await settle(tester);
    expect(find.text('filter'), findsOneWidget);
  });
}
