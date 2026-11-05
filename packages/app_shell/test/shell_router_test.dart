import 'package:app_shell/lecture_library.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// A shell's router under the apps' `MaterialApp`: go_router recognises it
/// as a Material app, so plain `builder:` routes and the error page open as
/// Material pages, and the error page's Home goes to the shell's home.
void main() {
  Future<GoRouter> pump(WidgetTester tester, {String home = '/'}) async {
    final router = shellRouter(
      initialLocation: '/',
      homeLocation: home,
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Text('home'),
          routes: [
            GoRoute(path: 'next', builder: (_, _) => const Text('next')),
            GoRoute(path: 'main', builder: (_, _) => const Text('main')),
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

  testWidgets('an unknown location shows the Material error page', (
    tester,
  ) async {
    final router = await pump(tester);
    router.go('/nowhere');
    await tester.pumpAndSettle();

    expect(find.text('Page Not Found'), findsOneWidget);
    final route = ModalRoute.of(tester.element(find.text('Page Not Found')));
    expect(route, isA<MaterialRouteTransitionMixin<dynamic>>());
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
