import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_sections/text_sections.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_testing.dart';

/// 1 פתיחה, 2 בינה, 2.1 אורך.
final _chapter = <TextNode>[
  const TextNode(
    label: 'פתיחה',
    children: [TextLine(id: 'l1', text: 'שורה ראשונה1 של הפרק')],
  ),
  const TextNode(
    label: 'בינה',
    children: [
      TextNode(
        label: 'אורך',
        children: [TextLine(id: 'l2', text: 'שורה שניה')],
      ),
    ],
  ),
];

void main() {
  late List<String> opened;

  Future<void> pump(WidgetTester tester, {ReadingPlace? lastRead}) async {
    opened = [];
    final container = await readerTestContainer(
      text: _chapter,
      layout: const SectionedTextLayout(),
      lastRead: lastRead,
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      ContentsTestApp(container: container, onOpen: opened.add),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the contents sum chapters up by their top labels and open '
      'a section', (tester) async {
    await pump(tester);
    expect(find.text('פתיחה · בינה'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Show sections').first);
    await tester.pumpAndSettle();
    expect(find.text('2.1'), findsOneWidget);
    await tester.tap(find.text('אורך'));
    await tester.pumpAndSettle();
    expect(opened, ['/text/chapter_01?line=l2']);
  });

  testWidgets('continue reading names the section of the place', (
    tester,
  ) async {
    await pump(tester, lastRead: const ReadingPlace('chapter_01', 'l2'));
    expect(find.text('2.1  אורך'), findsOneWidget);
    expect(find.text('שורה שניה'), findsOneWidget);
  });
}
