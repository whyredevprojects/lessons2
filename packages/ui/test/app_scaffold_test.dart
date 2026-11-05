import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

/// AppScaffold's back button (the shells pass [AppScaffold.onBack] while
/// the current tab has a page to go back to) and its system-bar insets.
void main() {
  Future<void> pump(WidgetTester tester, {VoidCallback? onBack}) =>
      tester.pumpWidget(
        MaterialApp(
          home: AppScaffold(
            body: const SizedBox(),
            currentNavIndex: 0,
            onNavIndexChanged: (_) {},
            onBack: onBack,
          ),
        ),
      );

  testWidgets('no back button without onBack', (tester) async {
    await pump(tester);
    expect(find.byKey(TestKeys.appBarBack), findsNothing);
    expect(find.byType(BackButton), findsNothing);
  });

  for (final width in [390.0, 1200.0]) {
    testWidgets('with onBack, a back button that calls it ($width wide)', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var backs = 0;
      await pump(tester, onBack: () => backs++);
      expect(find.byKey(TestKeys.appBarBack), findsOneWidget);
      await tester.tap(find.byKey(TestKeys.appBarBack));
      expect(backs, 1);
    });
  }

  for (final width in [390.0, 1200.0]) {
    testWidgets('the bottom bar clears the system bars ($width wide)', (
      tester,
    ) async {
      const height = 844.0, gestureBar = 48.0, sideBar = 40.0;
      tester.view.physicalSize = Size(width, height);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(
        left: sideBar,
        bottom: gestureBar,
      );
      addTearDown(tester.view.reset);
      const bar = Key('bottomBar');
      await tester.pumpWidget(
        MaterialApp(
          home: AppScaffold(
            body: const SizedBox(),
            currentNavIndex: 0,
            onNavIndexChanged: (_) {},
            bottomBar: const SizedBox(key: bar, height: 64),
          ),
        ),
      );
      final rect = tester.getRect(find.byKey(bar));
      expect(rect.bottom, lessThanOrEqualTo(height - gestureBar));
      if (width > 600) {
        // The rail clears the side bar once, not twice.
        final rail = tester.getRect(find.byType(NavigationRail));
        expect(rail.left, sideBar);
      }
    });
  }
}
