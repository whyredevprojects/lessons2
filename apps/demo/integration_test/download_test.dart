import 'dart:io';

import 'package:app_shell/app_shell.dart';
import 'package:app_shell/app_shell_testing.dart';
import 'package:demo/demo_app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline/offline.dart';

import '_helpers.dart';

/// The https file lec1 downloads from. The mock catalog's classes point at
/// bundled `asset:///` tones, which the download service can't fetch, so
/// these tests swap lec1's audio for a real file (the player is faked, so
/// only the bytes matter). The default is a full-length class on the Shaar
/// HaYichud CDN: large enough that the download is seen in progress. Point
/// it elsewhere with `--dart-define=E2E_DOWNLOAD_URL=https://...`.
const _downloadUrl = String.fromEnvironment(
  'E2E_DOWNLOAD_URL',
  defaultValue:
      'https://media.shaarhayichudresources.com/Markel%20Advanced%20Compact%20Seminar/'
      'Edited%20advanced%20pt%202%20%2034-%20end/'
      '229%20Tape55-Side2-ch%2050%20%28edited%29.mp3',
);

const _lec1Title = 'In the Beginning';

/// Device / emulator only: these drive the real `IoDownloadService`
/// (background_downloader + Hive) and need network access.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('downloads', () {
    testWidgets(
      'download lec1 from its page: progress on Downloads, then downloaded; '
      'plays from file://, and streams again once removed',
      (tester) async {
        final harness = await _pumpWithDownloadableLec1(tester);
        addTearDown(harness.tearDown);
        final port = harness.audioPort;

        await _openLec1(tester);
        await _tapDownload(tester);

        // The record is saved before the task is queued, so the button turns
        // into a cancel-with-progress control right away.
        expect(_tooltipStartingWith('Cancel download $_lec1Title'), findsOne);

        // Downloads page: in progress first...
        await tester.tap(find.byKey(TestKeys.downloadsAction));
        await _pumpFor(tester);
        expectOnPage('downloads');
        expect(find.text('Downloading (1)'), findsOneWidget);
        expect(
          find.ancestor(
            of: find.byType(LinearProgressIndicator),
            matching: find.widgetWithText(ListTile, _lec1Title),
          ),
          findsOneWidget,
        );

        // ...then downloaded.
        await _pumpUntil(tester, find.text('1 class'));
        expect(find.text('Downloading (1)'), findsNothing);
        expect(find.widgetWithText(ListTile, _lec1Title), findsOneWidget);
        expect(find.byTooltip('Remove download'), findsOneWidget);

        // Back on the class: plays the file on the device.
        await tester.pageBack();
        await _pumpFor(tester);
        expect(find.byTooltip('Downloaded $_lec1Title'), findsOneWidget);
        await tester.tap(find.byKey(TestKeys.playPause));
        await _pumpFor(tester);
        expect(port.setSourceCalls.last.scheme, 'file');
        expect(port.setSourceCalls.last.path, endsWith('lec1.mp3'));
        final filePath = port.setSourceCalls.last.toFilePath();
        expect(File(filePath).existsSync(), isTrue);

        // Stop, so the next tap on play loads the class afresh.
        await tester.tap(find.byKey(TestKeys.stopLecture));
        await _pumpFor(tester);

        // Remove it from the Downloads page.
        await tester.tap(find.byKey(TestKeys.downloadsAction));
        await _pumpFor(tester);
        await tester.tap(find.byTooltip('Remove download'));
        await _pumpFor(tester);
        expect(find.text('No downloads yet.'), findsOneWidget);
        expect(File(filePath).existsSync(), isFalse);
        expect(DownloadRepository().get('lec1'), isNull);

        // Now it streams.
        await tester.pageBack();
        await _pumpFor(tester);
        expect(find.byTooltip('Download $_lec1Title'), findsOneWidget);
        await tester.tap(find.byKey(TestKeys.playPause));
        await _pumpFor(tester);
        expect(port.setSourceCalls.last, Uri.parse(_downloadUrl));
      },
    );

    testWidgets(
      'a downloaded file deleted outside the app: the class streams and shows '
      'as not downloaded',
      (tester) async {
        final harness = await _pumpWithDownloadableLec1(tester);
        addTearDown(harness.tearDown);
        final port = harness.audioPort;

        await _openLec1(tester);
        await _tapDownload(tester);
        await _pumpUntil(tester, find.byTooltip('Downloaded $_lec1Title'));

        final record = DownloadRepository().get('lec1');
        expect(record, isNotNull);
        expect(record!.isFinished, isTrue);
        expect(record.filePath, isNotEmpty);
        final file = File(record.filePath);
        expect(file.existsSync(), isTrue);

        // Storage cleared / file removed by another app.
        await file.delete();

        await tester.tap(find.byKey(TestKeys.playPause));
        await _pumpFor(tester);

        expect(port.setSourceCalls, hasLength(1));
        expect(port.setSourceCalls.single, Uri.parse(_downloadUrl));
        expect(DownloadRepository().get('lec1'), isNull);
        expect(find.byTooltip('Download $_lec1Title'), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);
      },
    );
  });

  group('autoplay', () {
    testWidgets(
      'on: completing lec1 starts lec2 from zero and the page follows it',
      (tester) async {
        final harness = await pumpApp(tester);
        addTearDown(harness.tearDown);
        final port = harness.audioPort;
        final container = _container(tester);

        // A saved position on lec2 that autoplay must not resume from.
        await container
            .read(userStateDataSourceProvider)
            .savePlaybackPosition(
              'lec2',
              const Duration(minutes: 5),
              duration: const Duration(minutes: 38),
            );

        await _openLec1(tester);
        expect(find.byTooltip('Autoplay on'), findsOneWidget);
        await tapAndSettle(tester, find.byKey(TestKeys.playPause));
        expect(port.setSourceCalls, hasLength(1));
        expect(port.setSourceCalls.single.path, endsWith('sample_tone_a.mp3'));

        port.emitPosition(const Duration(minutes: 44, seconds: 59));
        await tester.pumpAndSettle();
        final seeksBefore = port.seekCalls.length;

        port.emitProcessingState(AudioProcessingState.completed);
        await tester.pumpAndSettle();

        expect(port.setSourceCalls, hasLength(2));
        expect(port.setSourceCalls.last.path, endsWith('sample_tone_b.mp3'));
        // From zero: autoplay seeks lec2 to zero, never to its saved position.
        expect(port.seekCalls.skip(seeksBefore), everyElement(Duration.zero));
        expect(port.isPlaying, isTrue);

        final state = container.read(playbackProvider);
        expect(state.currentLecture?.id, 'lec2');
        expectOnPage('lecture');
        expect(find.text('The Flood Narrative'), findsWidgets);

        // lec1 is finished: completed, and no saved position to resume.
        final ds = container.read(userStateDataSourceProvider);
        expect(await ds.getPlaybackPosition('lec1'), isNull);
        expect(container.read(isLectureCompletedProvider('lec1')).value, true);
      },
    );

    testWidgets('off: completing lec1 parks it at zero, paused', (
      tester,
    ) async {
      final harness = await pumpApp(tester);
      addTearDown(harness.tearDown);
      final port = harness.audioPort;
      final container = _container(tester);

      await _openLec1(tester);
      await tapAndSettle(tester, find.byTooltip('Autoplay on'));
      expect(find.byTooltip('Autoplay off'), findsOneWidget);

      await tapAndSettle(tester, find.byKey(TestKeys.playPause));
      port.emitPosition(const Duration(minutes: 44, seconds: 59));
      await tester.pumpAndSettle();
      final pausesBefore = port.pauseCount;

      port.emitProcessingState(AudioProcessingState.completed);
      await tester.pumpAndSettle();

      expect(port.setSourceCalls, hasLength(1));
      expect(port.seekCalls.last, Duration.zero);
      expect(port.pauseCount, pausesBefore + 1);
      expect(port.isPlaying, isFalse);

      final state = container.read(playbackProvider);
      expect(state.currentLecture?.id, 'lec1');
      expect(state.isPlaying, isFalse);
      expectOnPage('lecture');
      expect(find.text(_lec1Title), findsWidgets);
    });
  });
}

/// [pumpApp], with lec1's audio pointing at [_downloadUrl].
///
/// `contentDataSourceProvider` is already overridden by `bootstrapDemoApp`
/// (a second override would assert), so this rewrites the class where the
/// lecture page loads it. Download and playback both take the page's
/// `Lecture`, so both see the https URL.
Future<TestHarness> _pumpWithDownloadableLec1(WidgetTester tester) {
  return pumpApp(
    tester,
    extraOverrides: [
      lectureProvider.overrideWith((ref, id) async {
        final lecture = await ref
            .watch(contentDataSourceProvider)
            .getLecture(id);
        if (id != 'lec1') return lecture;
        return lecture.copyWith(
          representations: [
            for (final m in lecture.representations)
              m.copyWith(url: _downloadUrl),
          ],
        );
      }),
    ],
  );
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(DemoApp)));

Future<void> _openLec1(WidgetTester tester) async {
  await tapAndSettle(tester, find.byKey(TestKeys.topLevelTile('top_torah')));
  await tapAndSettle(
    tester,
    find.byKey(TestKeys.navigationChildTile('nav:genesis')),
  );
  await tapAndSettle(
    tester,
    find.byKey(TestKeys.navigationChildTile('lecture:lec1')),
  );
  expectOnPage('lecture');
}

/// Taps lec1's Download. Pumps a fixed time rather than settling: the
/// progress spinner animates for as long as the download runs.
Future<void> _tapDownload(WidgetTester tester) async {
  final button = find.byTooltip('Download $_lec1Title');
  await tester.ensureVisible(button);
  await tester.pump();
  await tester.tap(button);
  await _pumpFor(tester);
}

Finder _tooltipStartingWith(String prefix) => find.byWidgetPredicate(
  (w) => w is Tooltip && (w.message?.startsWith(prefix) ?? false),
);

/// Pumps frames for [duration] of real time (downloads and Hive writes run
/// outside the fake clock), without waiting for animations to settle.
Future<void> _pumpFor(
  WidgetTester tester, [
  Duration duration = const Duration(seconds: 1),
]) async {
  final end = DateTime.now().add(duration);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Pumps until [finder] finds something, failing after [timeout].
Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(minutes: 3),
}) async {
  final end = DateTime.now().add(timeout);
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) {
      fail('Timed out after $timeout waiting for $finder');
    }
    await tester.pump(const Duration(milliseconds: 250));
  }
  await tester.pump();
}
