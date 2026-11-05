import 'package:app_shell/lecture_library.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Under Flutter's own `MaterialApp`, go_router (18+) no longer recognises a
/// Material app; the shells' routes still have to open as Material pages.
void main() {
  Future<GoRouter> pump(WidgetTester tester, {String home = '/'}) async {
    final router = GoRouter(
      errorPageBuilder: materialErrorPage(homeLocation: home),
      routes: [
        materialRoute(
          path: '/',
          builder: (_, _) => const Text('home'),
          routes: [
            materialRoute(path: 'next', builder: (_, _) => const Text('next')),
            materialRoute(path: 'main', builder: (_, _) => const Text('main')),
            materialRoute(path: 'old', redirect: (_, _) => '/next'),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    return router;
  }

  testWidgets('routes open as Material page routes', (tester) async {
    final router = await pump(tester);
    router.go('/next');
    await tester.pumpAndSettle();

    final route = ModalRoute.of(tester.element(find.text('next')));
    expect(route, isA<MaterialRouteTransitionMixin<dynamic>>());
  });

  testWidgets('a builder-less route redirects', (tester) async {
    final router = await pump(tester);
    router.go('/old');
    await tester.pumpAndSettle();

    expect(find.text('next'), findsOneWidget);
  });

  testWidgets('an unknown location shows the Material error page', (
    tester,
  ) async {
    final router = await pump(tester);
    router.go('/nowhere');
    await tester.pumpAndSettle();

    expect(find.text('Page Not Found'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets("the error page's Home goes to the shell's home location", (
    tester,
  ) async {
    final router = await pump(tester, home: '/main');
    router.go('/nowhere');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('main'), findsOneWidget);
  });
}
