import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = MockContentDataSource();

  test('the home list ends with one extra top-level item', () async {
    final items = (await source.getHomeData()).topLevelItems;
    expect(items.where((i) => i.extra).map((i) => i.id), ['top_archive']);
    expect(items.last.extra, isTrue);
    expect((await source.getNavigationTag('archive')).extra, isTrue);
  });

  test('a normal tag holds an extra sub-tag', () async {
    final children = await source.getChildren(
      const UserTarget.navigationTag('torah'),
    );
    expect(
      [
        for (final c in children)
          if (c.extra) c.title,
      ],
      ['Genesis: Early Recordings'],
    );
  });

  test('a normal tag holds an extra series', () async {
    final children = await source.getChildren(
      const UserTarget.navigationTag('philosophy'),
    );
    expect(
      [
        for (final c in children)
          if (c.extra) c.title,
      ],
      ['Philosophy Sessions (unedited)'],
    );
  });

  test('a normal series holds an extra lecture, listed only by it', () async {
    final lectures = await source.getSeriesLectures('series1');
    expect(
      [
        for (final l in lectures)
          if (l.extra) l.id,
      ],
      ['lec11'],
    );
    expect((await source.getSeries('series1')).extra, isFalse);
    final exodus = await source.getChildren(
      const UserTarget.navigationTag('exodus'),
    );
    expect(
      exodus.whereType<LectureChild>().map((c) => c.lecture.id),
      isNot(contains('lec11')),
    );
  });
}
