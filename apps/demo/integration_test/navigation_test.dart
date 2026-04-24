import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ui/ui.dart';

import '_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'drill into Torah > Genesis > a lecture, then climb back via breadcrumbs',
    (tester) async {
      final harness = await pumpApp(tester);
      addTearDown(harness.tearDown);

      expectOnPage('home');

      await tapAndSettle(
        tester,
        find.byKey(TestKeys.topLevelTile('top_torah')),
      );
      expectOnPage('navigation');

      await tapAndSettle(
        tester,
        find.byKey(TestKeys.navigationChildTile('navigationTag:genesis')),
      );
      expectOnPage('navigation');

      await tapAndSettle(
        tester,
        find.byKey(TestKeys.navigationChildTile('lecture:lec1')),
      );
      expectOnPage('lecture');

      expect(find.byKey(TestKeys.breadcrumbItem(0)), findsOneWidget);
      expect(find.byKey(TestKeys.breadcrumbItem(1)), findsOneWidget);

      await tapAndSettle(tester, find.byKey(TestKeys.breadcrumbItem(0)));
      expectOnPage('navigation');
    },
  );

  testWidgets(
    'series navigation: Torah > Exodus > The Ten Commandments shows lecture list',
    (tester) async {
      final harness = await pumpApp(tester);
      addTearDown(harness.tearDown);

      await tapAndSettle(
        tester,
        find.byKey(TestKeys.topLevelTile('top_torah')),
      );
      await tapAndSettle(
        tester,
        find.byKey(TestKeys.navigationChildTile('navigationTag:exodus')),
      );
      await tapAndSettle(
        tester,
        find.byKey(TestKeys.navigationChildTile('series:series1')),
      );
      expectOnPage('series');

      expect(find.byKey(TestKeys.seriesLectureTile('lec4')), findsOneWidget);
      expect(find.byKey(TestKeys.seriesLectureTile('lec5')), findsOneWidget);
      expect(find.byKey(TestKeys.seriesLectureTile('lec6')), findsOneWidget);

      await tapAndSettle(tester, find.byKey(TestKeys.seriesLectureTile('lec4')));
      expectOnPage('lecture');
    },
  );

  testWidgets('bottom nav switches between Home and Favorites', (tester) async {
    final harness = await pumpApp(tester);
    addTearDown(harness.tearDown);

    expectOnPage('home');

    await tapAndSettle(tester, find.byIcon(Icons.favorite_outline));
    expectOnPage('favorites');

    await tapAndSettle(tester, find.byIcon(Icons.home_outlined));
    expectOnPage('home');
  });
}
