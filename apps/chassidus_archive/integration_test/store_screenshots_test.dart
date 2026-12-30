// Opens the pages the App Store listing shows, on the real data, and says
// when each is ready: tool/ios_screenshots.sh takes the pictures, from outside
// the app so that they have the status bar. It fails when a page doesn't open
// or the audio doesn't start, so it is a check of the iOS app too.
import 'dart:async';

import 'package:app_shell/app_shell.dart';
import 'package:chassidus_archive/archive_app.dart';
import 'package:chassidus_archive/bootstrap.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:text_library/text_library.dart';
import 'package:text_shell/text_shell.dart';

/// Rabbi Yossi Jacobson on Tanya, chapter 2, whose text follows the class.
const _classOnText = '11297';

/// Rabbi Noson Gurary on the same chapter, with notes.
const _classWithNotes = 'c-ahb';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('the pages of the App Store listing', (tester) async {
    Future<void> wait(int seconds) async {
      for (var i = 0; i < seconds * 4; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
    }

    // The script answers the line with a picture; the page holds meanwhile.
    Future<void> shot(String name) async {
      await wait(3);
      debugPrint('SCREENSHOT $name');
      await wait(6);
    }

    unawaited(bootstrapArchive());
    // The first time it is opened it downloads its data.
    for (var i = 0; i < 60 && find.byType(ArchiveApp).evaluate().isEmpty; i++) {
      await wait(1);
    }
    await wait(3);
    final app = ProviderScope.containerOf(
      tester.element(find.byType(ArchiveApp)),
    );
    final router = app.read(appRouterProvider);

    expect(find.text('The Rebbe'), findsOneWidget);
    await shot('1_home');

    // An iPad has room for a sefer's chapters; a phone shows its parts.
    final wide = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    router.go(
      wide > 700 ? '/nav/work:tanya%2Flikkutei_amarim' : '/nav/work:tanya',
    );
    await wait(2);
    expect(find.text('Likkutei Amarim'), findsWidgets);
    await shot('2_sefer');

    final lecture = await app
        .read(contentDataSourceProvider)
        .getLecture(_classOnText);
    await app.read(playbackProvider.notifier).load(lecture);
    router.go(TextRoutes.chapter('tanya/likkutei_amarim:2'));
    await wait(8);
    final playback = app.read(playbackProvider);
    debugPrint('PLAYBACK $playback');
    expect(playback.position, greaterThan(Duration.zero));
    await shot('3_text');

    router.go('/lecture/$_classWithNotes');
    await wait(2);
    expect(find.text('Summary'), findsOneWidget);
    await shot('4_notes');

    router.go(contentsLocation('rambam'));
    await wait(2);
    expect(find.text('Sefer Ahavah'), findsOneWidget);
    await shot('5_library');
    debugPrint('SCREENSHOTS DONE');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
