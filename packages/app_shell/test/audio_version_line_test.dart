import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import 'support/shell_harness.dart';

/// The offer of another audio version, on a class's page and in Settings.

const _alternate = AlternateAudio(
  id: 'clean',
  title: 'Clean sound',
  description: 'Play classes with the sound cleaned up',
  offer: 'A clean version is also available',
  active: 'Playing the clean version',
);

final _both = lec('a').copyWith(
  representations: const [
    MediaRepresentation(id: 'o', url: 'https://x/a.mp3', type: 'audio'),
    MediaRepresentation(
      id: 'c',
      url: 'https://x/a-clean.mp3',
      type: 'audio',
      version: 'clean',
    ),
  ],
);

void main() {
  late FakeUserStateDataSource userState;
  late FakeDownloadService downloads;
  late GoRouter router;

  Future<void> pump(
    WidgetTester tester, {
    String id = 'a',
    AlternateAudio? alternate = _alternate,
    List<DownloadedLecture> records = const [],
  }) async {
    phoneView(tester, width: 430);
    userState = FakeUserStateDataSource();
    downloads = FakeDownloadService(initial: records);
    final container = ProviderContainer(
      overrides: [
        contentDataSourceProvider.overrideWithValue(
          FakeContent([_both, lec('b')]),
        ),
        userStateDataSourceProvider.overrideWithValue(userState),
        audioPlayerPortProvider.overrideWithValue(FakeAudioPlayerPort()),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        downloadServiceProvider.overrideWithValue(downloads),
        allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
        downloadsSupportedProvider.overrideWithValue(true),
        alternateAudioProvider.overrideWithValue(alternate),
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
    router.go(LibraryPaths.lecture(id));
    await settle(tester);
  }

  testWidgets('offers the other version, remembers the choice, and offers '
      'the way back', (tester) async {
    await pump(tester);
    expect(find.text(_alternate.offer), findsOneWidget);
    await tester.tap(find.byKey(TestKeys.audioVersionAction));
    await settle(tester);
    expect(userState.appSettings.audioVersion, 'clean');
    expect(find.text(_alternate.active), findsOneWidget);
    await tester.tap(find.byKey(TestKeys.audioVersionAction));
    await settle(tester);
    expect(userState.appSettings.audioVersion, isNull);
    expect(find.text(_alternate.offer), findsOneWidget);
  });

  testWidgets('nothing for a class without it', (tester) async {
    await pump(tester, id: 'b');
    expect(find.byKey(TestKeys.playPause), findsOneWidget);
    expect(find.byKey(TestKeys.audioVersionNote), findsNothing);
  });

  testWidgets('nothing in an app without one', (tester) async {
    await pump(tester, alternate: null);
    expect(find.byKey(TestKeys.playPause), findsOneWidget);
    expect(find.byKey(TestKeys.audioVersionNote), findsNothing);
    router.go(settingsPath);
    await settle(tester);
    expect(find.byKey(TestKeys.settingsAudioVersion), findsNothing);
  });

  testWidgets('a download in the version not chosen says so', (tester) async {
    await pump(tester, records: [record('a')]);
    // It is the original, which is what is chosen.
    expect(find.text(_alternate.offer), findsOneWidget);
    await tester.tap(find.byKey(TestKeys.audioVersionAction));
    await settle(tester);
    expect(find.textContaining('Your download of this class'), findsOneWidget);
    expect(find.byKey(TestKeys.audioVersionAction), findsNothing);
  });

  testWidgets('Settings has a switch for it', (tester) async {
    await pump(tester);
    router.go(settingsPath);
    await settle(tester);
    expect(find.text(_alternate.title), findsOneWidget);
    await tester.tap(find.byKey(TestKeys.settingsAudioVersion));
    await settle(tester);
    expect(userState.appSettings.audioVersion, 'clean');
  });
}
