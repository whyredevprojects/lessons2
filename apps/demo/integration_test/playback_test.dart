import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'open lec1, tap play, fake port emits playing → mini-player appears',
    (tester) async {
      final harness = await pumpApp(tester);
      addTearDown(harness.tearDown);

      await tapAndSettle(
        tester,
        find.byKey(TestKeys.topLevelTile('top_torah')),
      );
      await tapAndSettle(
        tester,
        find.byKey(TestKeys.navigationChildTile('nav:genesis')),
      );
      await tapAndSettle(
        tester,
        find.byKey(TestKeys.navigationChildTile('lecture:lec1')),
      );

      await tapAndSettle(tester, find.byKey(TestKeys.playPause));

      harness.audioPort.emitPlaying(true);
      harness.audioPort.emitDuration(const Duration(minutes: 45));
      harness.audioPort.emitPosition(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      // Leave the lecture page so the mini-player is no longer suppressed.
      await tapAndSettle(tester, find.byKey(TestKeys.navHome));
      expect(find.byKey(TestKeys.miniPlayer), findsOneWidget);

      await tapAndSettle(tester, find.byKey(TestKeys.miniPlayer));
      expectOnPage('lecture');
    },
  );

  testWidgets('skip forward seeks exactly 10 s ahead (100 s to 110 s)', (
    tester,
  ) async {
    final harness = await pumpApp(tester);
    addTearDown(harness.tearDown);

    await tapAndSettle(tester, find.byKey(TestKeys.topLevelTile('top_torah')));
    await tapAndSettle(
      tester,
      find.byKey(TestKeys.navigationChildTile('nav:genesis')),
    );
    await tapAndSettle(
      tester,
      find.byKey(TestKeys.navigationChildTile('lecture:lec1')),
    );
    await tapAndSettle(tester, find.byKey(TestKeys.playPause));

    harness.audioPort.emitPlaying(true);
    harness.audioPort.emitPosition(const Duration(seconds: 100));
    await tester.pumpAndSettle();

    await tapAndSettle(tester, find.byKey(TestKeys.skipForward));

    expect(harness.audioPort.seekCalls, isNotEmpty);
    expect(harness.audioPort.seekCalls.last, const Duration(seconds: 110));
  });

  testWidgets('playback error shown via PlaybackErrorListener SnackBar', (
    tester,
  ) async {
    final harness = await pumpApp(tester);
    addTearDown(harness.tearDown);

    await tapAndSettle(tester, find.byKey(TestKeys.topLevelTile('top_torah')));
    await tapAndSettle(
      tester,
      find.byKey(TestKeys.navigationChildTile('nav:genesis')),
    );
    await tapAndSettle(
      tester,
      find.byKey(TestKeys.navigationChildTile('lecture:lec1')),
    );
    await tapAndSettle(tester, find.byKey(TestKeys.playPause));
    await tester.pumpAndSettle();

    harness.audioPort.emitError('network drop');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(SnackBar), findsOneWidget);
  });
}
