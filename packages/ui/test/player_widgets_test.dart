import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  group('MiniPlayer', () {
    MiniPlayer player({
      bool isPlaying = false,
      bool isLoading = false,
      Duration position = Duration.zero,
      Duration? duration = const Duration(minutes: 10),
      double speed = 1.0,
      VoidCallback? onPlayPause,
      VoidCallback? onStop,
      VoidCallback? onSkipForward,
      VoidCallback? onSkipBackward,
      ValueChanged<Duration>? onSeek,
      ValueChanged<double>? onSetSpeed,
      String? currentTopic,
      VoidCallback? onShowTopics,
    }) => MiniPlayer(
      title: 'A class',
      isPlaying: isPlaying,
      isLoading: isLoading,
      position: position,
      duration: duration,
      speed: speed,
      onPlayPause: onPlayPause ?? () {},
      onTap: () {},
      onStop: onStop,
      onSkipForward: onSkipForward,
      onSkipBackward: onSkipBackward,
      onSeek: onSeek,
      onSetSpeed: onSetSpeed,
      currentTopic: currentTopic,
      onShowTopics: onShowTopics,
    );

    testWidgets('skip tooltips match the 10 s skip', (tester) async {
      await tester.pumpWidget(
        _wrap(player(onSkipBackward: () {}, onSkipForward: () {})),
      );
      expect(find.byTooltip('Back 10s'), findsOneWidget);
      expect(find.byTooltip('Forward 10s'), findsOneWidget);
    });

    testWidgets('loading: a spinner and no play/pause button', (tester) async {
      await tester.pumpWidget(_wrap(player(isLoading: true)));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byKey(TestKeys.playPause), findsNothing);
    });

    testWidgets('the play/pause icon follows isPlaying and taps report', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(_wrap(player(onPlayPause: () => taps++)));
      expect(
        find.descendant(
          of: find.byKey(TestKeys.playPause),
          matching: find.byIcon(Icons.play_arrow),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(TestKeys.playPause));
      expect(taps, 1);

      await tester.pumpWidget(_wrap(player(isPlaying: true)));
      expect(
        find.descendant(
          of: find.byKey(TestKeys.playPause),
          matching: find.byIcon(Icons.pause),
        ),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('the slider is disabled without a duration', (tester) async {
      await tester.pumpWidget(_wrap(player(duration: null, onSeek: (_) {})));
      expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);

      await tester.pumpWidget(
        _wrap(player(duration: Duration.zero, onSeek: (_) {})),
      );
      expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
    });

    testWidgets('the slider is disabled without onSeek', (tester) async {
      await tester.pumpWidget(_wrap(player()));
      expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
    });

    testWidgets('seeking reports a position proportional to the duration', (
      tester,
    ) async {
      final seeks = <Duration>[];
      await tester.pumpWidget(
        _wrap(player(position: const Duration(minutes: 2), onSeek: seeks.add)),
      );
      final slider = find.byType(Slider);
      expect(tester.widget<Slider>(slider).value, closeTo(0.2, 1e-9));
      await tester.tap(slider);
      expect(seeks, [const Duration(minutes: 5)]);
    });

    testWidgets('a sideways drag seeks once, when it ends', (tester) async {
      final seeks = <Duration>[];
      await tester.pumpWidget(_wrap(player(onSeek: seeks.add)));
      final slider = find.byType(Slider);
      final finger = await tester.startGesture(tester.getCenter(slider));
      for (var i = 0; i < 5; i++) {
        // It may wander up once it has set out sideways.
        await finger.moveBy(Offset(20, i < 2 ? 0 : -60));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(seeks, isEmpty);
      expect(tester.widget<Slider>(slider).value, greaterThan(0.5));
      expect(tester.widget<Slider>(slider).label, startsWith('06:'));
      await finger.up();
      await tester.pumpAndSettle();
      expect(seeks, hasLength(1));
      expect(seeks.single, greaterThan(const Duration(minutes: 5)));
      expect(tester.widget<Slider>(slider).value, 0);
    });

    testWidgets('a swipe up or down from the slider does not seek', (
      tester,
    ) async {
      final seeks = <Duration>[];
      await tester.pumpWidget(_wrap(player(onSeek: seeks.add)));
      final slider = find.byType(Slider);
      for (final (dy, wait) in [(-20.0, 0), (20.0, 0), (-20.0, 300)]) {
        final finger = await tester.startGesture(tester.getCenter(slider));
        await tester.pump(Duration(milliseconds: wait));
        for (var i = 0; i < 8; i++) {
          await finger.moveBy(Offset(6, dy));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await finger.up();
        await tester.pumpAndSettle();
      }
      expect(seeks, isEmpty);
      expect(tester.widget<Slider>(slider).value, 0);

      // The next tap is a tap again.
      await tester.tap(slider);
      expect(seeks, hasLength(1));
    });

    testWidgets('a swipe from a slider on a page scrolls the page', (
      tester,
    ) async {
      final seeks = <Duration>[];
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              controller: scroll,
              children: [
                const SizedBox(height: 300),
                SeekSlider(
                  position: Duration.zero,
                  duration: const Duration(minutes: 10),
                  onSeek: seeks.add,
                ),
                const SizedBox(height: 3000),
              ],
            ),
          ),
        ),
      );
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(Slider)),
      );
      // Long enough for the slider to take it for a tap.
      await tester.pump(const Duration(milliseconds: 300));
      for (var i = 0; i < 8; i++) {
        await finger.moveBy(const Offset(4, -20));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await finger.up();
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(100));
      expect(seeks, isEmpty);
    });

    testWidgets('a mouse seeks whichever way it moves', (tester) async {
      final seeks = <Duration>[];
      await tester.pumpWidget(_wrap(player(onSeek: seeks.add)));
      final mouse = await tester.startGesture(
        tester.getCenter(find.byType(Slider)),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(milliseconds: 200));
      await mouse.moveBy(const Offset(0, 30));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(seeks, [const Duration(minutes: 5)]);
    });

    testWidgets('the keyboard and a screen reader seek', (tester) async {
      final semantics = tester.ensureSemantics();
      final seeks = <Duration>[];
      await tester.pumpWidget(
        _wrap(player(position: const Duration(minutes: 5), onSeek: seeks.add)),
      );
      tester.semantics.increase(
        find.semantics.byAction(SemanticsAction.increase),
      );
      await tester.pumpAndSettle();
      expect(seeks.single, greaterThan(const Duration(minutes: 5)));

      Focus.of(
        tester.element(
          find
              .descendant(
                of: find.byType(Slider),
                matching: find.byType(CompositedTransformTarget),
              )
              .first,
        ),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(seeks, hasLength(2));
      expect(seeks.last, lessThan(const Duration(minutes: 5)));
      semantics.dispose();
    });

    testWidgets('a position past the duration is clamped', (tester) async {
      await tester.pumpWidget(
        _wrap(player(position: const Duration(minutes: 12), onSeek: (_) {})),
      );
      expect(tester.takeException(), isNull);
      expect(tester.widget<Slider>(find.byType(Slider)).value, 1.0);
    });

    testWidgets('the menu button shows a speed other than 1×', (tester) async {
      await tester.pumpWidget(_wrap(player(onSetSpeed: (_) {})));
      expect(find.text('1×'), findsNothing);

      await tester.pumpWidget(_wrap(player(speed: 1.5, onSetSpeed: (_) {})));
      expect(find.text('1.5×'), findsOneWidget);
    });

    testWidgets('picking a speed reports it', (tester) async {
      final picked = <double>[];
      await tester.pumpWidget(_wrap(player(onSetSpeed: picked.add)));
      await tester.tap(find.byKey(TestKeys.playerMenu));
      await tester.pumpAndSettle();
      expect(find.text('1×'), findsOneWidget);
      await tester.tap(find.byKey(TestKeys.playerMenuSpeed));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1.25×').last);
      await tester.pumpAndSettle();
      expect(picked, [1.25]);
    });

    testWidgets('optional controls appear only with their callbacks', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(player()));
      expect(find.byKey(TestKeys.skipBackward), findsNothing);
      expect(find.byKey(TestKeys.skipForward), findsNothing);
      expect(find.byKey(TestKeys.showTopics), findsNothing);
      expect(find.byTooltip('Stop'), findsNothing);
      expect(find.byKey(TestKeys.playerMenu), findsNothing);
      expect(find.byKey(TestKeys.miniPlayerTopic), findsNothing);

      var stops = 0, back = 0, fwd = 0, topics = 0;
      await tester.pumpWidget(
        _wrap(
          player(
            onStop: () => stops++,
            onSkipBackward: () => back++,
            onSkipForward: () => fwd++,
            onShowTopics: () => topics++,
            onSetSpeed: (_) {},
            currentTopic: 'Unity',
          ),
        ),
      );
      expect(find.text('Now: Unity'), findsOneWidget);
      expect(find.byKey(TestKeys.playerMenu), findsOneWidget);
      await tester.tap(find.byTooltip('Stop'));
      await tester.tap(find.byKey(TestKeys.skipBackward));
      await tester.tap(find.byKey(TestKeys.skipForward));
      await tester.tap(find.byKey(TestKeys.showTopics));
      expect([stops, back, fwd, topics], [1, 1, 1, 1]);
    });
  });

  group('DownloadButton', () {
    testWidgets('downloading at 0: indeterminate, 0%', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const DownloadButton(status: DownloadStatus.downloading, title: 'X'),
        ),
      );
      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(indicator.value, isNull);
      expect(find.byTooltip('Cancel download X (0%)'), findsOneWidget);
    });

    testWidgets('downloading at 0.4: determinate, 40%, tap cancels', (
      tester,
    ) async {
      var cancels = 0, downloads = 0;
      await tester.pumpWidget(
        _wrap(
          DownloadButton(
            status: DownloadStatus.downloading,
            progress: 0.4,
            onCancel: () => cancels++,
            onDownload: () => downloads++,
          ),
        ),
      );
      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(indicator.value, 0.4);
      expect(find.byTooltip('Cancel download (40%)'), findsOneWidget);
      await tester.tap(find.byType(DownloadButton));
      expect(cancels, 1);
      expect(downloads, 0);
    });

    testWidgets('not downloaded: a tap downloads', (tester) async {
      var downloads = 0;
      await tester.pumpWidget(
        _wrap(
          DownloadButton(
            status: DownloadStatus.notDownloaded,
            title: 'X',
            onDownload: () => downloads++,
          ),
        ),
      );
      expect(find.byTooltip('Download X'), findsOneWidget);
      await tester.tap(find.byType(DownloadButton));
      expect(downloads, 1);
    });
  });

  group('DownloadStatusGlyph', () {
    for (final status in [null, DownloadStatus.notDownloaded]) {
      testWidgets('shows nothing for $status', (tester) async {
        await tester.pumpWidget(_wrap(DownloadStatusGlyph(status: status)));
        expect(find.byType(Icon), findsNothing);
        expect(find.byType(Tooltip), findsNothing);
      });
    }

    testWidgets('marks downloaded and downloading', (tester) async {
      await tester.pumpWidget(
        _wrap(const DownloadStatusGlyph(status: DownloadStatus.downloaded)),
      );
      expect(find.byIcon(Icons.offline_pin), findsOneWidget);
      expect(find.byTooltip('Downloaded'), findsOneWidget);

      await tester.pumpWidget(
        _wrap(const DownloadStatusGlyph(status: DownloadStatus.downloading)),
      );
      expect(find.byIcon(Icons.downloading), findsOneWidget);
      expect(find.byTooltip('Downloading'), findsOneWidget);
    });
  });
}
