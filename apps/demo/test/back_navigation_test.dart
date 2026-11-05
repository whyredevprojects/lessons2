import 'package:app_shell/app_shell.dart';
import 'package:app_shell/app_shell_testing.dart';
import 'package:data_mock/data_mock.dart';
import 'package:demo/demo_app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

/// The demo app (lecture shell, mock catalog): Back after drilling into the
/// library goes up one level at a time, not straight to the top.

Future<GoRouter> _pumpDemo(WidgetTester tester, {double height = 844}) async {
  tester.view.physicalSize = Size(430, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final downloads = FakeDownloadService();
  final container = ProviderContainer(
    overrides: [
      contentDataSourceProvider.overrideWithValue(MockContentDataSource()),
      userStateDataSourceProvider.overrideWithValue(FakeUserStateDataSource()),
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
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const DemoApp()),
  );
  await _settle(tester);
  return container.read(appRouterProvider);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(key));
  await _settle(tester);
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await _settle(tester);
}

/// The location of the page on screen.
String _location(GoRouter r) => r.state.uri.path;

String _visiblePage() {
  for (final id in ['home', 'navigation', 'lecture', 'series', 'metaTag']) {
    if (find.byKey(TestKeys.page(id)).hitTestable().evaluate().isNotEmpty) {
      return id;
    }
  }
  return 'none';
}

/// Home > Torah > Genesis > class lec1, by taps.
Future<GoRouter> _drill(WidgetTester tester) async {
  final r = await _pumpDemo(tester);
  expect(_location(r), '/');
  await _tap(tester, TestKeys.topLevelTile('top_torah'));
  expect(_location(r), '/nav/torah');
  await _tap(tester, TestKeys.navigationChildTile('nav:genesis'));
  expect(_location(r), '/nav/genesis');
  await _tap(tester, TestKeys.navigationChildTile('lecture:lec1'));
  expect(_location(r), '/lecture/lec1');
  return r;
}

void main() {
  testWidgets('Android system Back goes up one level at a time', (
    tester,
  ) async {
    final r = await _drill(tester);
    for (final (location, page) in [
      ('/nav/genesis', 'navigation'),
      ('/nav/torah', 'navigation'),
      ('/', 'home'),
    ]) {
      await _back(tester);
      expect(_location(r), location);
      expect(_visiblePage(), page);
    }
  });

  testWidgets('the app bar back button goes up one level', (tester) async {
    final r = await _drill(tester);
    await _tap(tester, TestKeys.appBarBack);
    expect(_location(r), '/nav/genesis');
    expect(_visiblePage(), 'navigation');
  });

  testWidgets('Back returns to a section list where it was scrolled', (
    tester,
  ) async {
    final r = await _pumpDemo(tester, height: 420);
    await tester.ensureVisible(find.byKey(TestKeys.topLevelTile('top_torah')));
    await _settle(tester);
    await _tap(tester, TestKeys.topLevelTile('top_torah'));
    expect(_location(r), '/nav/torah');
    final torahScroll = find
        .descendant(
          of: find.byKey(TestKeys.page('navigation')).hitTestable(),
          matching: find.byType(Scrollable),
        )
        .first;
    final genesis = find.byKey(TestKeys.navigationChildTile('nav:genesis'));
    await tester.ensureVisible(genesis);
    await _settle(tester);
    final state = tester.state<ScrollableState>(torahScroll);
    final atTap = state.position.pixels;

    await tester.tap(genesis);
    await _settle(tester);
    expect(_location(r), '/nav/genesis');
    await _back(tester);
    expect(_location(r), '/nav/torah');
    // The same list, not a rebuilt one, at the same place.
    expect(tester.state<ScrollableState>(torahScroll), same(state));
    expect(state.position.pixels, atTap);
  });
}
