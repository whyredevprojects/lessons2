import 'package:app_data/app_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final language in InterfaceLanguage.values) {
    testWidgets('the first download in ${language.code}', (tester) async {
      final words = lookupAppLocalizations(language.locale);
      final progress = ValueNotifier(const DataProgress(done: 1, total: 4));
      var retried = 0;
      // A small phone with large print.
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        FirstDownloadApp(
          title: 'App',
          icon: const SizedBox(),
          language: language,
          theme: ThemeData(),
          darkTheme: ThemeData(),
          themeMode: ThemeMode.light,
          progress: progress,
          onRetry: () => retried++,
        ),
      );
      expect(find.text(words.dataOnce), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        0.25,
      );
      progress.value = const DataProgress(trouble: DataTrouble.offline);
      await tester.pump();
      expect(find.text(words.dataOffline), findsOneWidget);
      await tester.ensureVisible(find.text(words.dataTryNow));
      await tester.tap(find.text(words.dataTryNow));
      expect(retried, 1);
    });
  }

  testWidgets('the strip goes when all is here; the app stays', (tester) async {
    final progress = ValueNotifier(const DataProgress(done: 1, total: 4));
    await tester.pumpWidget(
      MaterialApp(
        home: DownloadStrip(
          progress: progress,
          child: const Material(child: TextField()),
        ),
      ),
    );
    expect(find.textContaining('25%'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'kept');
    progress.value = const DataProgress();
    await tester.pump();
    expect(find.textContaining('%'), findsNothing);
    expect(find.text('kept'), findsOneWidget);
  });
}
