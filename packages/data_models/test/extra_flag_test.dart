import 'dart:convert';

import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('extra', () {
    test('JSON written before the field existed reads as not extra', () {
      expect(
        Lecture.fromJson({'id': 'l', 'title': 'L', 'durationSeconds': 1.0})
            .extra,
        isFalse,
      );
      expect(Series.fromJson({'id': 's', 'title': 'S'}).extra, isFalse);
      expect(NavigationTag.fromJson({'id': 't', 'title': 'T'}).extra, isFalse);
      expect(
        TopLevelItem.fromJson({
          'id': 'i',
          'title': 'I',
          'target': {'runtimeType': 'navigationTag', 'tagId': 't'},
        }).extra,
        isFalse,
      );
    });

    test('round-trips through JSON', () {
      const lecture = Lecture(
        id: 'l',
        title: 'L',
        durationSeconds: 1,
        extra: true,
      );
      expect(Lecture.fromJson(lecture.toJson()).extra, isTrue);
      const tag = NavigationTag(id: 't', title: 'T', extra: true);
      expect(NavigationTag.fromJson(tag.toJson()).extra, isTrue);
      const series = Series(id: 's', title: 'S', extra: true);
      expect(Series.fromJson(series.toJson()).extra, isTrue);
      const item = TopLevelItem(
        id: 'i',
        title: 'I',
        target: TopLevelTarget.navigationTag('t'),
        extra: true,
      );
      expect(
        TopLevelItem.fromJson(
          jsonDecode(jsonEncode(item)) as Map<String, dynamic>,
        ).extra,
        isTrue,
      );
    });

    test("NavigationChild.extra is the wrapped item's own flag", () {
      expect(
        const NavigationChild.subTag(
          NavigationTag(id: 't', title: 'T', extra: true),
        ).extra,
        isTrue,
      );
      expect(
        const NavigationChild.series(Series(id: 's', title: 'S', extra: true))
            .extra,
        isTrue,
      );
      expect(
        const NavigationChild.lecture(
          Lecture(id: 'l', title: 'L', durationSeconds: 1, extra: true),
        ).extra,
        isTrue,
      );
      expect(
        const NavigationChild.lecture(
          Lecture(id: 'l', title: 'L', durationSeconds: 1),
        ).extra,
        isFalse,
      );
      expect(
        const NavigationChild.metaTag(
          MetaTag(id: 'm', title: 'M', category: 'c'),
        ).extra,
        isFalse,
      );
    });
  });
}
