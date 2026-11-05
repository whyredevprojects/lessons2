import 'dart:async';

import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:app_shell/src/router/web_history.dart';
import 'package:data_mock/data_mock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import 'support/shell_harness.dart';

/// The web: the app's own Back (the app bar's back button, a breadcrumb)
/// goes back through the browser's history when it holds the pages being
/// left, so the browser's Back and Forward keep matching the app.

/// The browser's session history as the engine keeps it: the entries the
/// app writes, and Back/Forward delivered to the app as the engine does.
class _Browser {
  _Browser(this.tester);
  final WidgetTester tester;
  final entries = <Map<String, Object?>>[];
  var index = -1;
  final historyGoCalls = <int>[];

  void install() {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.navigation,
      (call) async {
        if (call.method != 'routeInformationUpdated') return null;
        final args = Map<String, Object?>.from(call.arguments as Map);
        if (args['replace'] == true && index >= 0) {
          entries[index] = args;
        } else {
          entries.removeRange(index + 1, entries.length);
          entries.add(args);
          index++;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        null,
      ),
    );
    WebBackHistory.debugHistoryGo = (delta) {
      historyGoCalls.add(delta);
      scheduleMicrotask(() => _move(delta));
    };
    addTearDown(() => WebBackHistory.debugHistoryGo = null);
  }

  /// The browser's Back (-1) or Forward (1) button.
  Future<void> press(int delta) async {
    await _move(delta);
    await settle(tester);
  }

  Future<void> _move(int delta) async {
    index += delta;
    final entry = entries[index];
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.navigation.name,
      const JSONMethodCodec().encodeMethodCall(
        MethodCall('pushRouteInformation', {
          'location': entry['uri'],
          'state': entry['state'],
        }),
      ),
      (_) {},
    );
  }

  /// The address bar.
  String get location => Uri.parse(entries[index]['uri']! as String).path;
}

class _App {
  late final GoRouter router;
  late final _Browser browser;

  Future<void> pump(WidgetTester tester) async {
    phoneView(tester, width: 430);
    browser = _Browser(tester)..install();
    final downloads = FakeDownloadService();
    final container = ProviderContainer(
      overrides: [
        contentDataSourceProvider.overrideWithValue(MockContentDataSource()),
        userStateDataSourceProvider.overrideWithValue(
          FakeUserStateDataSource(),
        ),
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

  /// The page on screen.
  String get location => router.state.uri.path;

  Future<void> tap(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.tap(find.byKey(key));
    await settle(tester);
  }

  /// Home > Torah > Genesis > class lec1, by taps.
  Future<void> drill(WidgetTester tester) async {
    await tap(tester, TestKeys.topLevelTile('top_torah'));
    await tap(tester, TestKeys.navigationChildTile('nav:genesis'));
    await tap(tester, TestKeys.navigationChildTile('lecture:lec1'));
    expect(location, '/lecture/lec1');
    expect(browser.location, '/lecture/lec1');
  }

  /// The app and the address bar show [path].
  void expectAt(String path) {
    expect(location, path);
    expect(browser.location, path);
  }
}

void main() {
  testWidgets('the back button goes back through the history, which '
      'then still matches the app', (tester) async {
    final app = _App();
    await app.pump(tester);
    await app.drill(tester);
    final entries = app.browser.entries.length;

    await app.tap(tester, TestKeys.appBarBack);
    app.expectAt('/nav/genesis');
    // Back an entry, none written.
    expect(app.browser.historyGoCalls, [-1]);
    expect(app.browser.entries, hasLength(entries));

    // The browser's Forward returns to the class, its Back goes on up.
    await app.browser.press(1);
    app.expectAt('/lecture/lec1');
    await app.browser.press(-1);
    await app.browser.press(-1);
    app.expectAt('/nav/torah');

    await app.tap(tester, TestKeys.appBarBack);
    app.expectAt('/');
    expect(app.browser.index, 0);
    expect(find.byKey(TestKeys.appBarBack), findsNothing);
  });

  testWidgets('a breadcrumb goes back the entries above its page', (
    tester,
  ) async {
    final app = _App();
    await app.pump(tester);
    await app.drill(tester);
    // Torah > Genesis: the Torah crumb.
    await app.tap(tester, TestKeys.breadcrumbItem(0));
    app.expectAt('/nav/torah');
    expect(app.browser.historyGoCalls, [-2]);
    await app.browser.press(-1);
    app.expectAt('/');
  });

  testWidgets('after a tab switch the history no longer holds the pages: '
      'the back button pops', (tester) async {
    final app = _App();
    await app.pump(tester);
    await app.drill(tester);
    await app.tap(tester, TestKeys.navFavorites);
    await app.tap(tester, TestKeys.navHome);
    app.expectAt('/lecture/lec1');

    await app.tap(tester, TestKeys.appBarBack);
    // Back through the history would land on Favorites.
    expect(app.browser.historyGoCalls, isEmpty);
    app.expectAt('/nav/genesis');
  });

  testWidgets('after a jump to a class, its back button pops', (tester) async {
    final app = _App();
    await app.pump(tester);
    app.router.go('/lecture/lec1');
    await settle(tester);
    // The jump left the tab at [home, class]; the history's previous entry
    // is the page jumped from.
    await app.tap(tester, TestKeys.appBarBack);
    expect(app.browser.historyGoCalls, isEmpty);
    app.expectAt('/');
  });
}
