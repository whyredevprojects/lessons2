import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Source implements LectureTopicsSource {
  @override
  Future<LectureTopics?> topicsFor(String lectureId) async =>
      switch (lectureId) {
        'a' => const LectureTopics([
          LectureTopic(title: 'One', start: Duration(seconds: 10)),
          LectureTopic(title: 'Two', start: Duration(seconds: 60)),
        ]),
        'empty' => const LectureTopics([]),
        'boom' => throw Exception('offline'),
        _ => null,
      };
}

void main() {
  test('no topics source: no topics for any class', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(await c.read(lectureTopicsProvider('a').future), isNull);
  });

  test('topics from the source; none, empty or failing read as null', () async {
    final c = ProviderContainer(
      overrides: [lectureTopicsSourceProvider.overrideWithValue(_Source())],
    );
    addTearDown(c.dispose);
    expect((await c.read(lectureTopicsProvider('a').future))!.topics.length, 2);
    expect(await c.read(lectureTopicsProvider('x').future), isNull);
    expect(await c.read(lectureTopicsProvider('empty').future), isNull);
    expect(await c.read(lectureTopicsProvider('boom').future), isNull);
  });

  test('indexAt: the last topic started, null before the first', () {
    const t = LectureTopics([
      LectureTopic(title: 'One', start: Duration(seconds: 10)),
      LectureTopic(title: 'Two', start: Duration(seconds: 60)),
    ]);
    expect(t.indexAt(const Duration(seconds: 5)), isNull);
    expect(t.indexAt(const Duration(seconds: 10)), 0);
    expect(t.indexAt(const Duration(seconds: 59)), 0);
    expect(t.indexAt(const Duration(hours: 1)), 1);
  });
}
