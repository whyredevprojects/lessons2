import 'package:data_models/data_models.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

/// Lines between the rows of a list, in an app that has them.
void main() {
  const lectures = [
    Lecture(id: 'a', title: 'One', durationSeconds: 60),
    Lecture(id: 'b', title: 'Two', durationSeconds: 60),
    Lecture(id: 'c', title: 'Three', durationSeconds: 60),
  ];

  Future<void> show(WidgetTester tester, {required bool lines}) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: interfaceDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(
            extensions: [
              if (lines) const ListRowTheme(line: Color(0xFF112233)),
            ],
          ),
          home: Scaffold(
            body: SeriesScreen(
              series: const Series(id: 's', title: 'S', lectureRefs: []),
              lectures: lectures,
              onLectureTapped: (_) {},
              onToggleFavorite: () {},
            ),
          ),
        ),
      );

  Finder row(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(ListRow));
  PaintPattern line() => paints..rect(color: const Color(0xFF112233));

  testWidgets('a line under every row but the last', (tester) async {
    await show(tester, lines: true);
    expect(row('One'), line());
    expect(row('Two'), line());
    expect(row('Three'), isNot(line()));
  });

  testWidgets('a playing row keeps its color', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorScheme: const ColorScheme.light(primary: Color(0xFF0000AA)),
          extensions: const [ListRowTheme(line: Color(0xFF112233))],
        ),
        home: const Scaffold(
          body: ListRow(
            last: false,
            child: ListTile(selected: true, title: Text('One')),
          ),
        ),
      ),
    );
    final text = tester.renderObject<RenderParagraph>(find.text('One'));
    expect(text.text.style!.color, const Color(0xFF0000AA));
  });

  testWidgets('an app without them has plain rows', (tester) async {
    await show(tester, lines: false);
    expect(row('One'), isNot(line()));
  });
}
