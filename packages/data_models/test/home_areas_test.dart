import 'dart:convert';

import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';

TopLevelItem _tile(String id) =>
    TopLevelItem(id: id, title: id, target: TopLevelTarget.navigationTag(id));

void main() {
  final en = ContentArea(
    id: 'en',
    title: 'English',
    topLevelItems: [_tile('a')],
  );
  final yi = ContentArea(
    id: 'yi',
    title: 'Yiddish',
    topLevelItems: [_tile('b')],
  );

  group('areaFor', () {
    test('is null for a catalog without areas', () {
      expect(const HomeData().areaFor('en'), isNull);
    });

    test('is the only area, whatever is saved', () {
      final home = HomeData(areas: [en]);
      expect(home.areaFor(null), en);
      expect(home.areaFor('gone'), en);
    });

    test('is the saved area, or null until one is chosen', () {
      final home = HomeData(areas: [en, yi]);
      expect(home.areaFor('yi'), yi);
      expect(home.areaFor(null), isNull);
      expect(home.areaFor('gone'), isNull);
    });
  });

  test('allTopLevelItems covers every area', () {
    final home = HomeData(topLevelItems: [_tile('c')], areas: [en, yi]);
    expect(home.allTopLevelItems.map((t) => t.id), ['c', 'a', 'b']);
  });

  test('areas survive JSON; home data cached before them has none', () {
    final home = HomeData(areas: [en, yi]);
    expect(
      HomeData.fromJson(jsonDecode(jsonEncode(home)) as Map<String, dynamic>),
      home,
    );
    expect(HomeData.fromJson({'topLevelItems': <Object>[]}).areas, isEmpty);
  });
}
