import 'package:flutter_test/flutter_test.dart';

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
        find.byKey(TestKeys.navigationChildTile('nav:genesis')),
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
        find.byKey(TestKeys.navigationChildTile('nav:exodus')),
      );
      await tapAndSettle(
        tester,
        find.byKey(TestKeys.navigationChildTile('series:series1')),
      );
      expectOnPage('series');

      expect(find.byKey(TestKeys.seriesLectureTile('lec4')), findsOneWidget);
      expect(find.byKey(TestKeys.seriesLectureTile('lec5')), findsOneWidget);
      expect(find.byKey(TestKeys.seriesLectureTile('lec6')), findsOneWidget);

      await tapAndSettle(
        tester,
        find.byKey(TestKeys.seriesLectureTile('lec4')),
      );
      expectOnPage('lecture');
    },
  );

  testWidgets('bottom nav switches between Home, Progress and Favorites', (
    tester,
  ) async {
    final harness = await pumpApp(tester);
    addTearDown(harness.tearDown);

    expectOnPage('home');

    await tapAndSettle(tester, find.byKey(TestKeys.navProgress));
    expectOnPage('progress');

    await tapAndSettle(tester, find.byKey(TestKeys.navFavorites));
    expectOnPage('favorites');

    await tapAndSettle(tester, find.byKey(TestKeys.navHome));
    expectOnPage('home');
  });
}
