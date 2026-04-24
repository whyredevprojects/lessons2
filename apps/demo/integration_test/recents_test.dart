import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ui/ui.dart';

import '_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'starting a lecture records it in recents and shows on home + Recents page',
    (tester) async {
      final harness = await pumpApp(tester);
      addTearDown(harness.tearDown);

      expect(find.byKey(TestKeys.recentsViewAll), findsNothing);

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
      await tapAndSettle(tester, find.byKey(TestKeys.playPause));

      await tester.pumpAndSettle();

      await tapAndSettle(tester, find.byIcon(Icons.home_outlined));
      expect(
        find.byKey(TestKeys.recentItemTile('lecture:lec1')),
        findsOneWidget,
      );
      expect(find.byKey(TestKeys.recentsViewAll), findsOneWidget);

      await tapAndSettle(tester, find.byKey(TestKeys.recentsViewAll));
      expectOnPage('recents');
      expect(
        find.byKey(TestKeys.recentsItemTile('lecture:lec1')),
        findsOneWidget,
      );

      await tapAndSettle(
        tester,
        find.byKey(TestKeys.recentsItemTile('lecture:lec1')),
      );
      expectOnPage('lecture');
    },
  );
}
