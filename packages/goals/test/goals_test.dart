import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goals/goals.dart';
import 'package:goals/src/class_goals.dart';
import 'package:goals/src/goal_providers.dart';
import 'package:hive_ce/hive_ce.dart';

Goal _goal(List<String> ids, {DateTime? createdAt}) => Goal(
  id: 'g',
  name: 'G',
  kind: 'classes',
  items: [for (final id in ids) GoalItem(id, seconds: 600)],
  createdAt: createdAt ?? DateTime(2026, 1, 10),
  usedAt: DateTime(2026, 1, 10),
);

/// Classes of 10 minutes; [missing] ones are no longer in the catalog.
class _Content implements ContentDataSource {
  _Content({this.missing = const {}});

  final Set<String> missing;

  @override
  Future<Lecture> getLecture(String id) async => missing.contains(id)
      ? throw ContentNotFoundException(kind: 'lecture', id: id)
      : Lecture(
          id: id,
          title: 'Class $id',
          durationSeconds: 600,
          representations: [
            MediaRepresentation(id: id, url: 'https://x/$id', type: 'audio'),
          ],
        );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Player extends PlaybackNotifier {
  @override
  PlaybackState build() => const PlaybackState();
}

void main() {
  group('a goal', () {
    test('goes on after the last one finished since it was set', () {
      final goal = _goal(['a', 'b', 'c', 'd']);
      String? next(Map<String, DateTime> done) => goal.nextAfterLast(done)?.id;
      expect(next({}), 'a');
      expect(next({'b': DateTime(2026, 1, 11)}), 'c');
      expect(
        next({'d': DateTime(2026, 1, 12), 'b': DateTime(2026, 1, 11)}),
        'a',
        reason: 'past its end, what was left out',
      );
      expect(
        next({'c': DateTime(2025)}),
        'a',
        reason: 'heard before it was a goal',
      );
      expect(
        next({'a': GoalStatus.longAgo, 'b': GoalStatus.longAgo}),
        'c',
        reason: 'done up to here',
      );
      expect(
        next({for (final id in 'abcd'.split('')) id: DateTime(2026, 2)}),
        isNull,
      );
    });

    test('holds each item once, and keeps its order when added to', () {
      final longer = _goal(['a', 'b']).adding(
        const [GoalItem('b'), GoalItem('c'), GoalItem('c')],
        sources: {'nav:x'},
      );
      expect([for (final i in longer.items) i.id], ['a', 'b', 'c']);
      expect(longer.sources, {'nav:x'});
      expect(
        longer.removing('a').sources,
        isEmpty,
        reason: 'the page is no longer all in it',
      );
    });

    test('is named after the way to its page', () {
      expect(goalName(['Tanya']), 'Tanya');
      expect(goalName(['Speakers', 'Rabbi A']), 'Rabbi A');
      expect(goalName(['Home', 'A', 'B', 'C']), 'A · B · C');
      expect(goalName(['Home', 'A', 'B', 'C', 'D']), 'A · C · D');
    });
  });

  group('the store', () {
    late Directory dir;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('goals');
      Hive.init(dir.path);
    });
    tearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });

    test('keeps goals across launches, and one it can\'t read costs only '
        'itself', () async {
      final store = await HiveGoalStore.open();
      await store.save(
        _goal(['a', 'b'])
            .copyWith(options: {'teacher': 't'}, sources: {'nav:1'}),
      );
      await store.setPlaying('g');
      await Hive.box<String>(HiveGoalStore.boxName).put('goal:bad', '{"id":1');
      await Hive.close();

      final again = await HiveGoalStore.open();
      final goal = again.read().single;
      expect(goal.name, 'G');
      expect(
        [for (final i in goal.items) (i.id, i.seconds)],
        [('a', 600), ('b', 600)],
      );
      expect(goal.options, {'teacher': 't'});
      expect(goal.sources, {'nav:1'});
      expect(goal.createdAt, DateTime(2026, 1, 10));
      expect(again.playing, 'g');
      await again.delete('g');
      expect(again.read(), isEmpty);
    });
  });

  group('classes', () {
    late FakeUserStateDataSource user;
    late MemoryGoalStore store;

    setUp(() {
      user = FakeUserStateDataSource();
      store = MemoryGoalStore();
    });

    ProviderContainer container({Set<String> missing = const {}}) {
      final c = ProviderContainer(
        retry: appRetry,
        overrides: [
          userStateDataSourceProvider.overrideWithValue(user),
          contentDataSourceProvider.overrideWithValue(
            _Content(missing: missing),
          ),
          playbackProvider.overrideWith(_Player.new),
          ...goalsOverrides(store: store),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    Future<GoalStatus> status(ProviderContainer c) {
      c.listen(classGoalStatusProvider('g'), (_, _) {});
      return c.read(classGoalStatusProvider('g').future);
    }

    test('counts what was heard, what is left and the last week', () async {
      await store.save(_goal(['a', 'b', 'c']));
      await user.markCompleted('a', durationSeconds: 600);
      await user.markCompleted('other', durationSeconds: 600);
      user.savePosition('c', const Duration(minutes: 4));
      await user.recordRecent(const UserTarget.lecture('c'), 'C');

      final s = await status(container());
      expect((s.done, s.total, s.finished), (1, 3, false));
      expect(s.left, '16 min left');
      expect(s.lately, '10 min heard in the last 7 days');
      expect(s.next?.id, 'c', reason: 'begun, so before b');
      expect(s.next?.hint, '6 min left');
    });

    test(
      'what is marked as done long ago is not lately, and has no date',
      () async {
        await store.save(_goal(['a']));
        await user.markCompleted(
          'a',
          durationSeconds: 600,
          at: GoalStatus.longAgo,
        );
        final s = await status(container());
        expect(s.finished, isTrue);
        expect(s.lately, isNull);
        expect(s.finishedAt, isNull);
        expect(s.next, isNull);
      },
    );

    test('goes past a class the catalog no longer has', () async {
      await store.save(_goal(['a', 'b']));
      expect((await status(container(missing: {'a'}))).next?.id, 'b');
      expect((await status(container(missing: {'a', 'b'}))).next, isNull);
    });

    test(
      'plays through the goal, past what is done, and stops at its end',
      () async {
        await store.save(_goal(['a', 'b', 'c', 'd']));
        await user.markCompleted('b', durationSeconds: 600);
        final c = container(missing: {'c'});
        final queue = c.read(lectureQueueProvider)!;
        expect(queue.holds('a'), isFalse, reason: 'nothing was played from it');
        await c.read(playingGoalProvider.notifier).set('g');
        expect(queue.holds('a'), isTrue);
        expect(queue.holds('elsewhere'), isFalse);
        expect((await queue.after('a'))?.id, 'd');
        expect(await queue.after('d'), isNull);
        await c.read(goalsProvider.notifier).remove('g');
        expect(queue.holds('a'), isFalse);
      },
    );
  });

  test('a page\'s classes are those of the pages under it, once', () async {
    final c = ProviderContainer(
      retry: appRetry,
      overrides: [
        contentDataSourceProvider.overrideWithValue(MockContentDataSource()),
      ],
    );
    addTearDown(c.dispose);
    final under = c.read(classesUnderProvider);
    final found = [
      for (final i in await under(const UserTarget.navigationTag('torah')))
        i.id,
    ];
    expect(found, contains('lec1'));
    expect(found.toSet(), hasLength(found.length));
    final one = await under(const UserTarget.lecture('lec1'));
    expect(one.single.id, 'lec1');
    expect(one.single.seconds, greaterThan(0));
  });
}
