// Opens the pages the App Store listing shows, on the real data, and says
// when each is ready: chassidus_archive's tool/ios_screenshots.sh takes the
// pictures, from outside the app so that they have the status bar. It fails
// when a page doesn't open or the audio doesn't start, so it is a check of
// the iOS app too.
import 'package:app_shell/app_shell.dart';
import 'package:emunas/bootstrap.dart';
import 'package:emunas/emunas_app.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show Text;
import 'package:text_shell/text_shell.dart';

/// On the Teivah of Noach, with notes.
const _classWithNotes = 'en-parsha-en-nch-01';

/// On Tanya, chapter 3, whose text follows the class.
const _classOnText = 'en-tanya-en-09';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('the pages of the App Store listing', (tester) async {
    Future<void> wait(int seconds) async {
      for (var i = 0; i < seconds * 4; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
    }

    // Pages load in their own time, slowly in a debug build on a simulator.
    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
        await wait(1);
      }
      if (finder.evaluate().isNotEmpty) return;
      debugPrint('SCREENSHOT missing');
      await wait(6);
      final shown = tester.widgetList<Text>(find.byType(Text));
      fail('No $finder among: ${shown.map((t) => t.data).join(' | ')}');
    }

    // The script answers the line with a picture; the page holds meanwhile.
    Future<void> shot(String name) async {
      await wait(3);
      debugPrint('SCREENSHOT $name');
      await wait(6);
    }

    await bootstrapEmunas();
    await waitFor(find.byType(EmunasApp));
    final app = ProviderScope.containerOf(
      tester.element(find.byType(EmunasApp)),
    );
    final router = app.read(appRouterProvider);

    // The first launch asks for the language.
    await waitFor(find.text('English'));
    await tester.tap(find.text('English'));
    await waitFor(find.text('Parsha'));
    await shot('1_home');

    Future<void> play(String id, Duration from) async {
      final lecture = await app.read(contentDataSourceProvider).getLecture(id);
      final player = app.read(playbackProvider.notifier);
      await player.load(lecture);
      await wait(4);
      await player.seek(from);
      await wait(4);
      final playback = app.read(playbackProvider);
      debugPrint('PLAYBACK $playback');
      expect(playback.position, greaterThan(from));
    }

    await play(_classWithNotes, const Duration(minutes: 2, seconds: 30));
    router.go('/lecture/$_classWithNotes');
    await waitFor(find.text('Summary'));
    await shot('2_class');

    await tester.tap(find.text('Chapters'));
    await wait(1);
    await tester.ensureVisible(find.text('Chapters'));
    await shot('3_chapters');

    await play(_classOnText, const Duration(minutes: 3, seconds: 5));
    router.go(TextRoutes.chapter('chapter-3'));
    await wait(3);
    await shot('4_tanya');

    router.go('/');
    await waitFor(find.text('Zmanim'));
    await tester.tap(find.text('Zmanim'));
    await waitFor(find.text('Elul'));
    await shot('5_zmanim');
    debugPrint('SCREENSHOTS DONE');
  }, timeout: const Timeout(Duration(minutes: 9)));
}
