import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

void main() {
  Widget screen({
    required bool on,
    VoidCallback? onToggle,
    Locale locale = const Locale('en'),
  }) => MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: LectureScreen(
        lecture: const Lecture(id: 'a', title: 'A class', durationSeconds: 60),
        onPlayPause: () {},
        onToggleFavorite: () {},
        onResourceTapped: (_) {},
        autoplayNext: on,
        onToggleAutoplay: onToggle,
      ),
    ),
  );

  testWidgets('autoplay is a named switch; its name and the switch each '
      'toggle it once', (tester) async {
    var toggles = 0;
    await tester.pumpWidget(screen(on: true, onToggle: () => toggles++));
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

    await tester.tap(find.text('Autoplay'));
    expect(toggles, 1);
    await tester.tap(find.byType(Switch));
    expect(toggles, 2);

    expect(
      tester.getSemantics(find.byKey(TestKeys.autoplayToggle)),
      isSemantics(label: 'Autoplay', hasToggledState: true, isToggled: true),
    );
    expect(
      tester.getSize(find.byKey(TestKeys.autoplayToggle)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('fits a narrow phone, in Hebrew', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      screen(on: false, onToggle: () {}, locale: const Locale('he')),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('ניגון רצוף'), findsOneWidget);
  });
}
