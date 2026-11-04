import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline/offline.dart';

DownloadedLecture _r(
  String id, {
  bool auto = true,
  bool inProgress = false,
  int day = 1,
  int? usedDay,
}) => DownloadedLecture(
  lectureId: id,
  title: id,
  filePath: inProgress ? '' : '/$id.mp3',
  downloadedAt: DateTime(2026, 1, day),
  taskId: inProgress ? 't-$id' : null,
  isAuto: auto,
  lastUsedAt: usedDay == null ? null : DateTime(2026, 1, usedDay),
);

List<String> _evict(
  List<DownloadedLecture> records, {
  Set<String> protectedIds = const {},
  Set<String> completedIds = const {},
  int maxKept = 2,
  int incoming = 0,
}) => idsToEvict(
  records: records,
  protectedIds: protectedIds,
  completedIds: completedIds,
  maxKept: maxKept,
  incoming: incoming,
);

void main() {
  test('within the limit nothing is removed', () {
    expect(_evict([_r('a'), _r('b')]), isEmpty);
  });

  test("the user's downloads neither count nor go", () {
    expect(
      _evict([_r('m1', auto: false), _r('m2', auto: false), _r('a'), _r('b')]),
      isEmpty,
    );
    expect(
      _evict([
        _r('m', auto: false, day: 1),
        _r('a', day: 2),
        _r('b', day: 3),
      ], maxKept: 1),
      ['a'],
    );
  });

  test('downloads under way count but are never removed', () {
    expect(
      _evict([
        _r('x', inProgress: true, day: 1).copyWith(progress: 0.5),
        _r('y', inProgress: true, day: 2).copyWith(progress: 0.1),
        _r('z', day: 3),
      ]),
      ['z'],
    );
    expect(
      _evict([
        _r('x', inProgress: true).copyWith(progress: 0.5),
        _r('y', inProgress: true).copyWith(progress: 0.5),
      ], maxKept: 1),
      isEmpty,
    );
  });

  test('downloads still waiting go after finished ones, so waiting for '
      'Wi-Fi cannot pile up past the limit', () {
    expect(
      _evict([
        _r('w1', inProgress: true, day: 1),
        _r('w2', inProgress: true, day: 2),
        _r('f', day: 9),
        _r('w3', inProgress: true, day: 3),
      ], maxKept: 1),
      ['f', 'w1', 'w2'],
    );
    expect(
      _evict(
        [
          _r('w1', inProgress: true, day: 1),
          _r('w2', inProgress: true, day: 2),
        ],
        protectedIds: {'w1'},
        maxKept: 1,
      ),
      ['w2'],
    );
  });

  test('protected classes are never removed', () {
    expect(
      _evict(
        [_r('a', day: 1), _r('b', day: 2), _r('c', day: 3)],
        protectedIds: {'a'},
      ),
      ['b'],
    );
    expect(
      _evict([_r('a'), _r('b'), _r('c')], protectedIds: {'a', 'b', 'c'}),
      isEmpty,
    );
  });

  test('completed classes go first, then the least recently used', () {
    expect(
      _evict(
        [_r('old', day: 1), _r('done', day: 5), _r('new', day: 9)],
        completedIds: {'done'},
        maxKept: 1,
      ),
      ['done', 'old'],
    );
  });

  test('last used falls back to the download date', () {
    expect(
      _evict([
        _r('a', day: 1, usedDay: 10),
        _r('b', day: 5),
        _r('c', day: 7, usedDay: 8),
      ]),
      ['b'],
    );
  });

  test('room is made for incoming downloads', () {
    expect(
      _evict([_r('a', day: 1), _r('b', day: 2)], maxKept: 3, incoming: 2),
      ['a'],
    );
  });

  test('look-ahead is capped one below what is kept', () {
    expect(effectiveLookAhead(2, 10), 2);
    expect(effectiveLookAhead(5, 3), 2);
    expect(effectiveLookAhead(5, 2), 1);
    expect(effectiveLookAhead(0, 10), 0);
  });
}
