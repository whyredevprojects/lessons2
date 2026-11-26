import 'package:app_core/app_core_testing.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/extra_tree_fixture.dart';

void main() {
  late ExtraTreeFixture source;
  late NextLectureFinder finder;

  setUp(() {
    source = ExtraTreeFixture();
    finder = NextLectureFinder(source);
  });

  Future<String?> next(String id, {String? seriesId}) async =>
      (await finder.findNext(source.lecture(id), seriesId: seriesId))?.$1.id;

  group('from a class that is not extra, extras are skipped', () {
    test('an extra sub-tag sibling', () async {
      expect(await next('a1'), 's1');
    });

    test('an extra lecture inside the series', () async {
      expect(await next('s1', seriesId: 'S'), 's3');
    });

    test('an extra series sibling', () async {
      expect(await next('a2'), 'a3');
    });

    test('the series it returns comes with its id', () async {
      final found = await finder.findNext(source.lecture('a1'));
      expect(found?.$2, 'S');
    });

    test('walks up and on as before', () async {
      expect(await next('s3', seriesId: 'S'), 'a2');
      expect(await next('a3'), 'b1');
    });
  });

  group('from an extra class', () {
    test('walks normally inside its extra root', () async {
      expect(await next('x1'), 'x2');
      expect(await next('x2'), 'xs1');
    });

    test('once out of its root, skips extras again', () async {
      // XS ends, then X ends: back in A, after X comes S (not Y, not s2).
      expect(await next('xs1', seriesId: 'XS'), 's1');
      // Y is its own root: after it, a3.
      expect(await next('y1', seriesId: 'Y'), 'a3');
    });

    test('an extra lecture is its own root', () async {
      expect(await next('s2', seriesId: 'S'), 's3');
    });

    test('an extra top-level tag that ends returns null', () async {
      expect(await next('e1'), isNull);
    });
  });
}
