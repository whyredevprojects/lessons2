import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/pages/chapter_reader_page.dart';
import 'package:text_shell/src/pages/text_home_page.dart';
import 'package:text_shell/text_shell.dart';
import 'package:ui/ui.dart';

/// Getting around the text shell: the Classes tab drills down by push, so
/// Back goes up one level; the app bar's back button shows below a tab's
/// root; Back at another tab's root goes to the start tab (the text);
/// links with no shell under them go to the text, not to Classes.

class _Source implements TextSource {
  @override
  Future<List<String>> chapterKeys() async => ['chapter_01', 'chapter 2/b'];

  @override
  Future<Chapter> chapter(String key) async => <TextNode>[
    TextNode(
      children: [const TextLine(id: 'l1', text: 'שורה א')],
    ),
  ];

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async => null;
}

class _Playback extends PlaybackNotifier {
  @override
  PlaybackState build() => const PlaybackState();

  @override
  Future<void> restoreLast() async {}
}

class _App {
  late final GoRouter router;
  final platformCalls = <String>[];

  Future<void> pump(WidgetTester tester, {String start = 'home'}) async {
    tester.view.physicalSize = const Size(430, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
    final downloads = FakeDownloadService();
    final container = ProviderContainer(
      overrides: [
        ...textShellOverrides(
          source: _Source(),
          settings: MemoryTextSettingsStore(),
          title: (_) => 'T',
        ),
        contentDataSourceProvider.overrideWithValue(MockContentDataSource()),
        userStateDataSourceProvider.overrideWithValue(
          FakeUserStateDataSource(
            settings: AppSettings(startDestination: start),
          ),
        ),
        playbackProvider.overrideWith(_Playback.new),
        downloadServiceProvider.overrideWithValue(downloads),
        allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
        downloadSettingsRepositoryProvider.overrideWithValue(
          FakeDownloadSettingsRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);
    router = container.read(textRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await _settle(tester);
  }

  String get location => router.state.uri.toString();
  String get reported => router.routeInformationProvider.value.uri.toString();

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await _settle(tester);
  }

  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await _settle(tester);
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Finder _key(Key key) => find.byKey(key);
final _back = find.byKey(TestKeys.appBarBack);
Finder _tab(TextTab tab) => find.text(tab.label(englishWords));

void main() {
  testWidgets('Classes tab: system Back goes up one level at a time', (
    tester,
  ) async {
    final app = _App();
    await app.pump(tester, start: 'classes');
    expect(app.location, '/');
    await app.tap(tester, _key(TestKeys.topLevelTile('top_torah')));
    await app.tap(tester, _key(TestKeys.navigationChildTile('nav:genesis')));
    await app.tap(tester, _key(TestKeys.navigationChildTile('lecture:lec1')));
    expect(app.location, '/lecture/lec1');
    expect(app.reported, '/lecture/lec1');

    for (final want in ['/nav/genesis', '/nav/torah', '/']) {
      await app.systemBack(tester);
      expect(app.location, want);
      expect(app.reported, want);
    }
  });

  testWidgets('the back button shows below a tab\'s root: in a chapter '
      'and in the Classes tab', (tester) async {
    final app = _App();
    await app.pump(tester);
    expect(find.byType(TextHomePage), findsOneWidget);
    expect(_back, findsNothing);

    app.router.go(TextRoutes.chapter('chapter_01'));
    await _settle(tester);
    expect(find.byType(ChapterReaderPage), findsOneWidget);
    expect(_back, findsOneWidget);
    await app.tap(tester, _back);
    expect(app.location, TextRoutes.home);
    expect(_back, findsNothing);

    await app.tap(tester, _tab(TextTab.classes));
    expect(_back, findsNothing);
    await app.tap(tester, _key(TestKeys.topLevelTile('top_torah')));
    expect(_back, findsOneWidget);
    await app.tap(tester, _back);
    expect(app.location, '/');
  });

  testWidgets('Back at another tab\'s root goes to the start tab; at the '
      'start tab\'s root it leaves the app', (tester) async {
    final app = _App();
    await app.pump(tester);
    await app.tap(tester, _tab(TextTab.favorites));
    expect(app.location, '/favorites');
    await app.systemBack(tester);
    expect(app.location, TextRoutes.home);
    expect(app.platformCalls, isNot(contains('SystemNavigator.pop')));

    // The Classes tab keeps its pages: Back walks them, then goes to Text.
    await app.tap(tester, _tab(TextTab.classes));
    await app.tap(tester, _key(TestKeys.topLevelTile('top_torah')));
    await app.systemBack(tester);
    expect(app.location, '/');
    await app.systemBack(tester);
    expect(app.location, TextRoutes.home);

    await app.systemBack(tester);
    expect(app.platformCalls, contains('SystemNavigator.pop'));
  });

  testWidgets('another chapter is a fresh page, not the last one\'s state', (
    tester,
  ) async {
    final app = _App();
    await app.pump(tester);
    app.router.go(TextRoutes.chapter('chapter_01'));
    await _settle(tester);
    final first = tester.state(find.byType(ChapterReaderPage));
    app.router.go(TextRoutes.chapter('chapter 2/b'));
    await _settle(tester);
    expect(tester.state(find.byType(ChapterReaderPage)), isNot(same(first)));
  });

  testWidgets('chapter keys are encoded in links and come back unchanged', (
    tester,
  ) async {
    expect(TextRoutes.chapter('chapter 2/b'), '/text/chapter%202%2Fb');
    final app = _App();
    await app.pump(tester);
    app.router.go(TextRoutes.chapter('chapter 2/b', lineId: 'l1'));
    await _settle(tester);
    expect(
      tester.widget<ChapterReaderPage>(find.byType(ChapterReaderPage)),
      isA<ChapterReaderPage>()
          .having((p) => p.chapterKey, 'chapterKey', 'chapter 2/b')
          .having((p) => p.lineId, 'lineId', 'l1'),
    );
  });

  testWidgets('Downloads reached by a link closes to the text', (tester) async {
    final app = _App();
    await app.pump(tester, start: 'favorites');
    app.router.go(downloadsPath);
    await _settle(tester);
    await app.tap(tester, find.byTooltip('Close'));
    expect(app.location, TextRoutes.home);
    expect(find.byType(TextHomePage), findsOneWidget);
  });

  testWidgets('the error page\'s Home goes to the text', (tester) async {
    final app = _App();
    await app.pump(tester, start: 'classes');
    app.router.go('/no/such/page');
    await _settle(tester);
    await app.tap(tester, find.text('Home'));
    expect(app.location, TextRoutes.home);
    expect(find.byType(TextHomePage), findsOneWidget);
  });
}
