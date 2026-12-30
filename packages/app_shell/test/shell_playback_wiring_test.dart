import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import 'support/shell_harness.dart';

/// The shell's playback wiring: the scaffold restores the last class and
/// keeps automatic downloads running; LecturePage follows autoplay and
/// edits the saved position of a class that isn't loaded.

/// The real player, counting [restoreLast] calls.
class _CountingPlayback extends PlaybackNotifier {
  _CountingPlayback(this.restores);

  final List<int> restores;

  @override
  Future<void> restoreLast() {
    restores.add(1);
    return super.restoreLast();
  }
}

class _Shell {
  _Shell({
    AppSettings settings = const AppSettings(),
    Map<String, Lecture> next = const {},
  }) : userState = MemoryUserState(settings: settings),
       resolver = MapResolver({...next});

  final a = lec('a'), b = lec('b'), c = lec('c');
  final player = FakeAudioPlayerPort();
  final downloads = FakeDownloadService();
  final MemoryUserState userState;
  final MapResolver resolver;
  final restores = <int>[];
  late final ProviderContainer container;
  late final GoRouter router;

  Future<void> pump(WidgetTester tester) async {
    phoneView(tester);
    container = ProviderContainer(
      overrides: [
        audioPlayerPortProvider.overrideWithValue(player),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        userStateDataSourceProvider.overrideWithValue(userState),
        contentDataSourceProvider.overrideWithValue(FakeContent([a, b, c])),
        nextLectureResolverProvider.overrideWithValue(resolver),
        playbackProvider.overrideWith(() => _CountingPlayback(restores)),
        downloadServiceProvider.overrideWithValue(downloads),
        allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
        downloadSettingsRepositoryProvider.overrideWithValue(
          FakeDownloadSettingsRepository(),
        ),
        downloadsSupportedProvider.overrideWithValue(true),
        autoDownloadThresholdProvider.overrideWithValue(
          const Duration(seconds: 1),
        ),
      ],
    );
    addTearDown(container.dispose);
    router = container.listen(appRouterProvider, (_, __) {}).read();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await settle(tester);
  }

  PlaybackNotifier get playback => container.read(playbackProvider.notifier);
  PlaybackState get state => container.read(playbackProvider);

  /// The location of the page on screen (pushed or replaced pages
  /// included, which `currentConfiguration.uri` leaves out).
  String get path => router.state.uri.path;

  Future<void> go(WidgetTester tester, String location) async {
    router.go(location);
    await settle(tester);
  }

  /// Plays [lecture] for [ms] of audio.
  Future<void> listen(
    WidgetTester tester,
    Lecture lecture, {
    int ms = 0,
  }) async {
    await playback.load(lecture);
    player
      ..emitProcessingState(AudioProcessingState.ready)
      ..emitPlaying(true);
    for (var p = 0; p <= ms; p += 200) {
      player.emitPosition(Duration(milliseconds: p));
    }
    await settle(tester);
  }

  Future<void> complete(WidgetTester tester) async {
    player.emitProcessingState(AudioProcessingState.completed);
    await settle(tester);
  }
}

void main() {
  group('the scaffold', () {
    testWidgets('restores the last class once, however often it rebuilds', (
      tester,
    ) async {
      final s = _Shell();
      await s.pump(tester);
      expect(s.restores, hasLength(1));

      await s.go(tester, '/lecture/a');
      await tester.tap(find.byKey(TestKeys.navFavorites));
      await settle(tester);
      await tester.tap(find.byKey(TestKeys.navHome));
      await settle(tester);
      expect(s.restores, hasLength(1));
    });

    testWidgets('keeps automatic downloads running with no other listener', (
      tester,
    ) async {
      final s = _Shell(
        settings: const AppSettings(
          autoDownload: true,
          autoDownloadLookAhead: 1,
          autoDownloadWifiOnly: false,
        ),
      );
      s.resolver.next['a'] = s.b;
      await s.pump(tester);
      // Navigating around doesn't drop the controller.
      await s.go(tester, '/favorites');
      await s.go(tester, '/');
      await s.listen(tester, s.a, ms: 1200);

      expect(s.downloads.requests, [
        (id: 'a', auto: true, wifiOnly: false),
        (id: 'b', auto: true, wifiOnly: false),
      ]);
      expect(s.container.read(autoDownloadControllerProvider), {'a', 'b'});
    });

    testWidgets('before the threshold, nothing is downloaded', (tester) async {
      final s = _Shell(settings: const AppSettings(autoDownload: true));
      await s.pump(tester);
      await s.listen(tester, s.a, ms: 600);
      expect(s.downloads.requests, isEmpty);
    });
  });

  group('LecturePage follows autoplay', () {
    testWidgets('viewing the playing class, the next one opens when it '
        'finishes', (tester) async {
      final s = _Shell(
        settings: const AppSettings(autoplayNext: true),
        next: {'a': lec('b')},
      );
      await s.pump(tester);
      await s.go(tester, '/lecture/a');
      await s.listen(tester, s.a);
      await s.complete(tester);

      expect(s.state.currentLecture?.id, 'b');
      expect(s.path, '/lecture/b');
      expect(
        s.router.routeInformationProvider.value.uri.path,
        '/lecture/b',
        reason: 'the URL follows',
      );
      expect(find.text('Class b'), findsWidgets);
    });

    testWidgets('in place: Back still goes where it went before', (
      tester,
    ) async {
      final s = _Shell(
        settings: const AppSettings(autoplayNext: true),
        next: {'a': lec('b')},
      );
      await s.pump(tester);
      await s.go(tester, '/lecture/c');
      s.router.push(LibraryPaths.lecture('a'));
      await settle(tester);
      await s.listen(tester, s.a);
      await s.complete(tester);
      expect(s.path, '/lecture/b');
      expect(find.text('Class b'), findsWidgets);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(s.path, '/lecture/c');
      expect(find.text('Class c'), findsWidgets);
    });

    testWidgets('in a tab in the background, it stays (no jump to it)', (
      tester,
    ) async {
      final s = _Shell(
        settings: const AppSettings(autoplayNext: true),
        next: {'a': lec('b')},
      );
      await s.pump(tester);
      await s.go(tester, '/lecture/a');
      await s.listen(tester, s.a);
      await tester.tap(find.byKey(TestKeys.navFavorites));
      await settle(tester);
      await s.complete(tester);

      expect(s.state.currentLecture?.id, 'b');
      expect(s.path, '/favorites');
      await tester.tap(find.byKey(TestKeys.navHome));
      await settle(tester);
      expect(s.path, '/lecture/a');
    });

    testWidgets('under Downloads, it stays and Downloads stays open', (
      tester,
    ) async {
      final s = _Shell(
        settings: const AppSettings(autoplayNext: true),
        next: {'a': lec('b')},
      );
      await s.pump(tester);
      await s.go(tester, '/lecture/a');
      await s.listen(tester, s.a);
      await tester.tap(find.byKey(TestKeys.downloadsAction));
      await settle(tester);
      await s.complete(tester);

      expect(s.state.currentLecture?.id, 'b');
      expect(s.path, '/downloads');
      expect(find.byKey(TestKeys.page('downloads')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(s.path, '/lecture/a');
    });

    testWidgets('viewing another class, it stays', (tester) async {
      final s = _Shell(
        settings: const AppSettings(autoplayNext: true),
        next: {'a': lec('b')},
      );
      await s.pump(tester);
      await s.go(tester, '/lecture/c');
      await s.listen(tester, s.a);
      await s.complete(tester);

      expect(s.state.currentLecture?.id, 'b');
      expect(s.path, '/lecture/c');
    });

    testWidgets('a class that ends without autoplay stays', (tester) async {
      final s = _Shell(
        settings: const AppSettings(autoplayNext: false),
        next: {'a': lec('b')},
      );
      await s.pump(tester);
      await s.go(tester, '/lecture/a');
      await s.listen(tester, s.a);
      await s.complete(tester);
      expect(s.state.currentLecture?.id, 'a');
      expect(s.path, '/lecture/a');
    });
  });

  group('LecturePage for a class that is not loaded', () {
    Future<_Shell> open(WidgetTester tester, Duration saved) async {
      final s = _Shell();
      // 600 s long (the catalog's length), no saved length.
      s.userState.savePosition('a', saved);
      await s.pump(tester);
      await s.go(tester, '/lecture/a');
      return s;
    }

    testWidgets('skip forward and back edit the saved position, never the '
        'player', (tester) async {
      final s = await open(tester, const Duration(seconds: 30));
      await tester.tap(find.byKey(TestKeys.skipForward));
      await settle(tester);
      await tester.tap(find.byKey(TestKeys.skipForward));
      await settle(tester);
      await tester.tap(find.byKey(TestKeys.skipBackward));
      await settle(tester);

      expect(
        [for (final save in s.userState.saves) save.position.inSeconds],
        [40, 50, 40],
      );
      expect(
        s.userState.saves.every(
          (save) =>
              save.id == 'a' && save.duration == const Duration(seconds: 600),
        ),
        isTrue,
      );
      expect(s.player.setSourceCalls, isEmpty);
      expect(s.player.seekCalls, isEmpty);
      expect(s.state.currentLecture, isNull);
    });

    testWidgets('skips are clamped to the start', (tester) async {
      final s = await open(tester, const Duration(seconds: 4));
      await tester.tap(find.byKey(TestKeys.skipBackward));
      await settle(tester);
      expect(s.userState.saves.single.position, Duration.zero);
    });

    testWidgets('skips are clamped to the end', (tester) async {
      final s = await open(tester, const Duration(seconds: 595));
      await tester.tap(find.byKey(TestKeys.skipForward));
      await settle(tester);
      expect(s.userState.saves.single.position, const Duration(seconds: 600));
    });

    testWidgets('a saved length takes over the catalog\'s', (tester) async {
      final s = _Shell();
      s.userState.savePosition(
        'a',
        const Duration(seconds: 95),
        duration: const Duration(seconds: 100),
      );
      await s.pump(tester);
      await s.go(tester, '/lecture/a');
      await tester.tap(find.byKey(TestKeys.skipForward));
      await settle(tester);
      expect(s.userState.saves.single, (
        id: 'a',
        position: const Duration(seconds: 100),
        duration: const Duration(seconds: 100),
      ));
    });

    testWidgets('seeking saves the position', (tester) async {
      final s = await open(tester, Duration.zero);
      await tester.tap(find.byType(Slider));
      await settle(tester);
      final saved = s.userState.saves.single;
      expect(saved.id, 'a');
      // The middle of the slider: about half of 600 s.
      expect(saved.position.inSeconds, inInclusiveRange(250, 350));
      expect(s.player.seekCalls, isEmpty);
    });

    testWidgets('Play loads the class', (tester) async {
      final s = await open(tester, const Duration(seconds: 30));
      await tester.tap(find.byKey(TestKeys.playPause));
      await settle(tester);
      expect(s.state.currentLecture?.id, 'a');
      expect(s.player.setSourceCalls.map((u) => u.path), ['/a.mp3']);
      // It resumes at the saved position.
      expect(s.player.seekCalls, [const Duration(seconds: 30)]);
      expect(s.player.playCount, 1);
    });
  });

  testWidgets('LecturePage for the loaded class: play/pause toggles the '
      'player; skips seek it', (tester) async {
    final s = _Shell();
    await s.pump(tester);
    await s.go(tester, '/lecture/a');
    await s.listen(tester, s.a, ms: 20000);
    final plays = s.player.playCount;

    await tester.tap(find.byKey(TestKeys.playPause));
    await settle(tester);
    expect(s.player.pauseCount, 1);
    s.player.emitPlaying(false);
    await settle(tester);

    await tester.tap(find.byKey(TestKeys.playPause));
    await settle(tester);
    expect(s.player.playCount, plays + 1);
    expect(s.player.setSourceCalls, hasLength(1), reason: 'no reload');

    await tester.tap(find.byKey(TestKeys.skipForward));
    await settle(tester);
    expect(s.player.seekCalls.last, const Duration(seconds: 30));
    final savesBefore = s.userState.saves.length;
    await tester.tap(find.byKey(TestKeys.skipBackward));
    await settle(tester);
    // The player is now at 30 s.
    expect(s.player.seekCalls.last, const Duration(seconds: 20));
    // Skips on the loaded class go to the player, not to saved positions.
    expect(s.userState.saves.length, savesBefore);
  });

  group('the sleep timer', () {
    testWidgets('is set from the class page, and shows there', (tester) async {
      final s = _Shell();
      await s.pump(tester);
      await s.go(tester, '/lecture/a');
      TextButton button() =>
          tester.widget(find.byKey(TestKeys.sleepTimerButton));
      expect(button().onPressed, isNull, reason: 'the class is not loaded');

      await s.listen(tester, s.a);
      await tester.tap(find.byKey(TestKeys.sleepTimerButton));
      await settle(tester);
      expect(find.byKey(TestKeys.sleepTimerOff), findsNothing);
      await tester.tap(find.byKey(TestKeys.sleepAfter(15)));
      await settle(tester);
      expect(find.byKey(TestKeys.sleepTimerSheet), findsNothing);
      expect(find.text('Sleep timer: 15 min left'), findsOneWidget);

      await tester.pump(const Duration(minutes: 15));
      await settle(tester);
      expect(s.player.isPlaying, isFalse);
      expect(find.text('Sleep timer'), findsOneWidget);
    });

    testWidgets('is set from the mini player, extended and turned off', (
      tester,
    ) async {
      final s = _Shell();
      await s.pump(tester);
      await s.listen(tester, s.a);
      expect(find.byKey(TestKeys.sleepTimerBar), findsNothing);
      await tester.tap(find.byKey(TestKeys.playerMenu));
      await settle(tester);
      await tester.tap(find.byKey(TestKeys.playerMenuSleepTimer));
      await settle(tester);
      await tester.tap(find.byKey(TestKeys.sleepAfter(10)));
      await settle(tester);

      await tester.tap(find.byKey(TestKeys.sleepTimerBar));
      await settle(tester);
      await tester.tap(find.byKey(TestKeys.sleepTimerAdd));
      await settle(tester);
      expect(find.text('Sleep timer: 20 min left'), findsOneWidget);

      await tester.tap(find.byKey(TestKeys.sleepTimerBar));
      await settle(tester);
      await tester.tap(find.byKey(TestKeys.sleepTimerOff));
      await settle(tester);
      expect(find.byKey(TestKeys.sleepTimerBar), findsNothing);
      expect(s.player.isPlaying, isTrue);
    });

    testWidgets('Stop and the speed are on the mini player and in its menu', (
      tester,
    ) async {
      final s = _Shell();
      await s.pump(tester);
      await s.listen(tester, s.a);
      await tester.tap(find.byKey(TestKeys.playerMenu));
      await settle(tester);
      await tester.tap(find.byKey(TestKeys.playerMenuSpeed));
      await settle(tester);
      await tester.tap(find.text('1.5×'));
      await settle(tester);
      expect(s.state.speed, 1.5);
      expect(find.text('1.5×'), findsOneWidget);

      await tester.tap(find.byTooltip('Stop'));
      await settle(tester);
      expect(s.state.currentLecture, isNull);
      expect(find.byKey(TestKeys.miniPlayer), findsNothing);
    });
  });
}
