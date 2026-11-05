import 'dart:io';

import 'package:app_shell/app_shell.dart';
import 'package:app_shell/app_shell_testing.dart';
import 'package:demo/bootstrap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:ui/ui.dart';

export 'package:integration_test/integration_test.dart';
export 'package:ui/ui.dart' show TestKeys;

class TestHarness {
  TestHarness({
    required this.hiveDir,
    required this.audioPort,
    required this.tester,
  });

  final Directory hiveDir;
  final FakeAudioPlayerPort audioPort;
  final WidgetTester tester;

  Future<void> tearDown() async {
    // Unmount the widget tree first so ProviderScope.dispose() fires and all
    // ref.onDispose callbacks (stream cancellations, Hive writes) complete
    // while Hive boxes are still open.
    await tester.pumpWidget(const SizedBox());
    await Hive.close();
    if (hiveDir.existsSync()) {
      await hiveDir.delete(recursive: true);
    }
  }
}

/// Boots the demo app on a fresh Hive dir with fake audio ports.
/// [extraOverrides] are added after the fakes (never override a provider
/// `bootstrapDemoApp` or this helper already overrides: Riverpod asserts).
Future<TestHarness> pumpApp(
  WidgetTester tester, {
  List<Override> extraOverrides = const [],
}) async {
  final dir = await Directory.systemTemp.createTemp('demo_e2e_');
  final fakePort = FakeAudioPlayerPort();
  final fakeSession = FakeAudioSessionPort();

  await bootstrapDemoApp(
    hivePath: dir.path,
    skipJustAudioBackground: true,
    extraOverrides: [
      audioPlayerPortProvider.overrideWithValue(fakePort),
      audioSessionPortProvider.overrideWithValue(fakeSession),
      ...extraOverrides,
    ],
  );

  await tester.pumpAndSettle();
  return TestHarness(hiveDir: dir, audioPort: fakePort, tester: tester);
}

Future<void> tapAndSettle(WidgetTester tester, Finder f) async {
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void expectOnPage(String pageIdName) {
  expect(
    find.byKey(TestKeys.page(pageIdName)),
    findsOneWidget,
    reason: 'Expected to be on PageId.$pageIdName',
  );
}
