import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_testing.dart';

/// The reader mounted by another shell, over a page of its own.
void main() {
  testWidgets('the next chapter replaces this one; Back leaves the text', (
    tester,
  ) async {
    final container = await readerTestContainer(
      text: const [
        TextNode(
          children: [TextLine(id: 'aaaaaaaa', text: 'שורה')],
        ),
      ],
      chapterKeys: const ['foreword', 'one', 'two'],
      overrides: [
        chapterNameProvider.overrideWithValue((key, i) => 'Tanya $key ($i)'),
      ],
    );
    addTearDown(container.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Text('the class'),
          routes: [chapterReaderRoute()],
        ),
      ],
    );
    addTearDown(router.dispose);
    // What the browser's history gets: whether each entry replaces the last.
    final replaced = <Object?>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.navigation, (call) async {
      if (call.method == 'routeInformationUpdated') {
        replaced.add((call.arguments as Map)['replace']);
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.navigation, null),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push(TextRoutes.chapter('foreword'));
    await tester.pumpAndSettle();
    expect(find.text('Tanya foreword (0)'), findsOneWidget);

    replaced.clear();
    await tester.tap(find.text('Tanya one (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tanya two (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Tanya two (2)'), findsOneWidget);
    expect(find.text('Tanya one (1)'), findsOneWidget);

    expect(replaced, [true, true]);

    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('the class'), findsOneWidget);
  });
}
