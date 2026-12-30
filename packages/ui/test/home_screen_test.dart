import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

/// The home page's top-level items: compact rows when none has an image,
/// cards when any has.

TopLevelItem _item(String id, {String? title, String? image, bool? extra}) =>
    TopLevelItem(
      id: id,
      title: title ?? 'Section $id',
      imageUrl: image,
      target: TopLevelTarget.navigationTag(id),
      extra: extra ?? false,
    );

Finder _tile(String id) => find.byKey(TestKeys.topLevelTile(id));

Future<void> _pump(
  WidgetTester tester,
  List<TopLevelItem> items, {
  double width = 390,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  ValueChanged<TopLevelItem>? onTapped,
}) {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: Directionality(textDirection: direction, child: child!),
      ),
      home: Scaffold(
        body: HomeScreen(
          homeData: HomeData(topLevelItems: items),
          onTopLevelItemTapped: onTapped ?? (_) {},
          onRecentItemTapped: (_) {},
        ),
      ),
    ),
  );
}

void main() {
  final plain = [for (final id in 'abcd'.split('')) _item(id)];

  testWidgets('without images: rows on a phone, one under another', (
    tester,
  ) async {
    TopLevelItem? tapped;
    await _pump(tester, plain, onTapped: (i) => tapped = i);
    expect(find.byType(Card), findsNothing);
    expect(tester.getSize(_tile('a')), const Size(390, 56));
    expect(tester.getTopLeft(_tile('b')), tester.getBottomLeft(_tile('a')));
    await tester.tap(_tile('b'));
    expect(tapped?.id, 'b');
  });

  for (final (width, columns) in [(600.0, 2), (840.0, 3), (1280.0, 3)]) {
    testWidgets('without images: $columns columns of low tiles at $width', (
      tester,
    ) async {
      await _pump(tester, plain, width: width);
      final first = tester.getTopLeft(_tile(plain.first.id));
      expect(
        plain.where((i) => tester.getTopLeft(_tile(i.id)).dy == first.dy),
        hasLength(columns),
      );
      expect(tester.getSize(find.byType(Card).first).height, 64);
      expect(
        tester.getCenter(find.text('Section a')).dy,
        tester.getCenter(find.byType(Card).first).dy,
      );
    });
  }

  for (final direction in TextDirection.values) {
    for (final width in [320.0, 600.0, 840.0]) {
      testWidgets('long titles fit in large text ($width, $direction)', (
        tester,
      ) async {
        await _pump(
          tester,
          [for (final i in plain) _item(i.id, title: 'A long title ' * 6)],
          width: width,
          textScale: 2,
          direction: direction,
        );
        expect(tester.takeException(), isNull);
        final tile = tester.getRect(_tile('a'));
        final title = tester.getRect(find.text('A long title ' * 6).first);
        expect(title.top, greaterThanOrEqualTo(tile.top));
        expect(title.bottom, lessThanOrEqualTo(tile.bottom));
        // The arrow is at the row's end, whichever side that is.
        final arrow = tester.getCenter(find.byIcon(Icons.chevron_right).first);
        expect(arrow.dx > title.center.dx, direction == TextDirection.ltr);
      });
    }
  }

  for (final width in [390.0, 1000.0]) {
    testWidgets('an image, even under More, makes them all cards ($width)', (
      tester,
    ) async {
      await _pump(tester, [
        ...plain.take(2),
        _item('old', image: 'https://example.com/a.png', extra: true),
      ], width: width);
      expect(find.byType(Card), findsNWidgets(2));
      expect(find.byType(ListTile), findsNothing);
    });
  }
}
