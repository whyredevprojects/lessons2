import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ui/ui.dart';

import '_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'favorite a lecture, see it on Favorites tab, unfavorite, gone',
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

      await tapAndSettle(tester, find.byKey(TestKeys.favoriteToggle));

      await tapAndSettle(tester, find.byIcon(Icons.favorite_outline));
      expectOnPage('favorites');

      expect(
        find.byKey(TestKeys.favoriteItemTile('lecture:lec1')),
        findsOneWidget,
      );

      await tapAndSettle(
        tester,
        find.byKey(TestKeys.favoriteItemTile('lecture:lec1')),
      );
      expectOnPage('lecture');

      await tapAndSettle(tester, find.byKey(TestKeys.favoriteToggle));

      await tapAndSettle(tester, find.byIcon(Icons.favorite_outline));
      expect(
        find.byKey(TestKeys.favoriteItemTile('lecture:lec1')),
        findsNothing,
      );
    },
  );

  testWidgets('favorite a series, it appears in Favorites', (tester) async {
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

    await tapAndSettle(tester, find.byKey(TestKeys.favoriteToggle));

    await tapAndSettle(tester, find.byIcon(Icons.favorite_outline));
    expect(
      find.byKey(TestKeys.favoriteItemTile('series:series1')),
      findsOneWidget,
    );
  });
}
