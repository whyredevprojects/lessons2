import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'deep-link /lecture/lec1 lands on lecture with breadcrumbs',
    (tester) async {
      final harness = await pumpApp(tester);
      addTearDown(harness.tearDown);

      final BuildContext ctx = tester.element(find.byKey(TestKeys.navHome));
      // ignore: use_build_context_synchronously
      ctx.go('/lecture/lec1');
      await tester.pumpAndSettle();

      expectOnPage('lecture');
      expect(find.byKey(TestKeys.breadcrumbItem(0)), findsOneWidget);
      expect(find.byKey(TestKeys.breadcrumbItem(1)), findsOneWidget);
    },
  );

  testWidgets('deep-link /series/series1 lands on series', (tester) async {
    final harness = await pumpApp(tester);
    addTearDown(harness.tearDown);

    final BuildContext ctx = tester.element(find.byKey(TestKeys.navHome));
    // ignore: use_build_context_synchronously
    ctx.go('/series/series1');
    await tester.pumpAndSettle();

    expectOnPage('series');
  });

  testWidgets('deep-link /meta/speaker_cohen lands on meta tag', (
    tester,
  ) async {
    final harness = await pumpApp(tester);
    addTearDown(harness.tearDown);

    final BuildContext ctx = tester.element(find.byKey(TestKeys.navHome));
    // ignore: use_build_context_synchronously
    ctx.go('/meta/speaker_cohen');
    await tester.pumpAndSettle();

    expectOnPage('metaTag');
  });
}
