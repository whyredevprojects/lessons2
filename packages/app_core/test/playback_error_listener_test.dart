import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/playback_harness.dart';

void main() {
  const message = 'Playback failed. Please try again.';

  Future<PlaybackHarness> pumpApp(
    WidgetTester tester, {
    bool messenger = true,
  }) async {
    final h = PlaybackHarness();
    addTearDown(h.dispose);
    h.notifier; // build, so the player's streams are followed
    final home = const Scaffold(body: Text('home'));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: h.container,
        child:
            messenger
                ? MaterialApp(
                  builder: (_, child) => PlaybackErrorListener(child: child!),
                  home: home,
                )
                : PlaybackErrorListener(child: MaterialApp(home: home)),
      ),
    );
    return h;
  }

  Future<void> fail(WidgetTester tester, PlaybackHarness h) async {
    h.player.emitError(StateError('network'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));
  }

  Future<void> dismiss(WidgetTester tester) async {
    ScaffoldMessenger.of(
      tester.element(find.text('home')),
    ).removeCurrentSnackBar();
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  }

  testWidgets('a new error shows a SnackBar with its message', (tester) async {
    final h = await pumpApp(tester);
    expect(find.byType(SnackBar), findsNothing);
    await fail(tester, h);
    expect(find.widgetWithText(SnackBar, message), findsOneWidget);
  });

  testWidgets('a change that keeps the same error does not show it again', (
    tester,
  ) async {
    final h = await pumpApp(tester);
    await fail(tester, h);
    await dismiss(tester);

    h.player.emitPosition(const Duration(seconds: 3));
    h.player.emitPlaying(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));
    expect(h.container.read(playbackProvider).error, message);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('an error cleared by a new load and set again shows again', (
    tester,
  ) async {
    final h = await pumpApp(tester);
    await fail(tester, h);
    await dismiss(tester);

    await h.load(lec('a'));
    await tester.pump();
    expect(h.container.read(playbackProvider).error, isNull);
    expect(find.byType(SnackBar), findsNothing);

    await fail(tester, h);
    expect(find.widgetWithText(SnackBar, message), findsOneWidget);
  });

  testWidgets('without a ScaffoldMessenger above it, an error does not '
      'crash', (tester) async {
    final h = await pumpApp(tester, messenger: false);
    await fail(tester, h);
    expect(tester.takeException(), isNull);
    expect(h.container.read(playbackProvider).error, message);
    expect(find.byType(SnackBar), findsNothing);
  });
}
