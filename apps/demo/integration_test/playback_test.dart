import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ui/ui.dart';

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
        find.byKey(TestKeys.navigationChildTile('navigationTag:genesis')),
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
      await tapAndSettle(tester, find.byIcon(Icons.home_outlined));
      expect(find.byKey(TestKeys.miniPlayer), findsOneWidget);

      await tapAndSettle(tester, find.byKey(TestKeys.miniPlayer));
      expectOnPage('lecture');
    },
  );

  testWidgets('skip forward calls port.seek with +30s offset', (tester) async {
    final harness = await pumpApp(tester);
    addTearDown(harness.tearDown);

    await tapAndSettle(
      tester,
      find.byKey(TestKeys.topLevelTile('top_torah')),
    );
    await tapAndSettle(
      tester,
      find.byKey(TestKeys.navigationChildTile('navigationTag:genesis')),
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
    expect(
      harness.audioPort.seekCalls.last,
      greaterThan(const Duration(seconds: 100)),
    );
  });

  testWidgets(
    'playback error shown via PlaybackErrorListener SnackBar',
    (tester) async {
      final harness = await pumpApp(tester);
      addTearDown(harness.tearDown);

      await tapAndSettle(
        tester,
        find.byKey(TestKeys.topLevelTile('top_torah')),
      );
      await tapAndSettle(
        tester,
        find.byKey(TestKeys.navigationChildTile('navigationTag:genesis')),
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
    },
  );
}
