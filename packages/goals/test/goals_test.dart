import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goals/goals.dart';
import 'package:goals/src/class_goals.dart';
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

  void show(PlaybackState now) => state = now;
}

class _Section extends Notifier<List<String>> {
  @override
  List<String> build() => ['a', 'b'];
}

void main() {
  test('groups are saved with a goal, and kept by what does not know them', () {
    final goal =
        Goal(
          id: 'g',
          name: 'Joy',
          kind: 'classes',
          items: const [GoalItem('a'), GoalItem('b'), GoalItem('c')],
          createdAt: DateTime(2026),
          usedAt: DateTime(2026),
          sources: const {'tag:x'},
        ).grouped(const [
          GoalGroup('Two', ids: ['a', 'b']),
          GoalGroup('A section', source: 'tag:x'),
        ]).madeByAi();
    final read = Goal.decode(goal.encode())!;
    expect(read.byAi, isTrue);
    expect(
      [for (final g in read.groups) (g.name, g.source, g.ids.length)],
      [('Two', null, 2), ('A section', 'tag:x', 0)],
    );
    // An older version copies `options` as they are.
    expect(read.copyWith(name: 'x').removing('a').groups, hasLength(2));
    final without = read.removingGroup(read.groups.last, {'c'});
    expect([for (final i in without.items) i.id], ['a', 'b']);
    expect(without.sources, isEmpty);
    expect(without.byAi, isTrue);
    expect(read.copyWith(options: {'groups': 'broken'}).groups, isEmpty);
  });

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
    });

    group('set from a page', () {
      List<GoalItem> page(String ids) => [
        for (final id in ids.split('')) GoalItem(id, followed: true),
      ];
      String ids(Goal goal) => [for (final i in goal.items) i.id].join();
      final goal = _goal(['x']).adding(page('bd'), sources: {'nav:1'});

      test('gets what the page gets, in its place', () {
        expect(ids(goal.following({'nav:1': page('abcde')})), 'xabcde');
        expect(goal.following({'nav:1': page('bd')}), same(goal));
      });

      test('loses what the page loses, but nothing picked itself', () {
        expect(ids(goal.following({'nav:1': page('b')})), 'xb');
        final picked = goal.adding(const [GoalItem('d')]);
        expect(ids(picked.following({'nav:1': page('b')})), 'xbd');
      });

      test('keeps out what was taken out, until it is added again', () {
        final without = goal.removing('b');
        expect(ids(without.following({'nav:1': page('bcd')})), 'xcd');
        final again = without.adding(page('b'));
        expect(ids(again.following({'nav:1': page('bcd')})), 'xdbc');
      });

      test('is left alone by a page that can\'t be read', () {
        expect(ids(goal.following({})), 'xbd');
        expect(ids(goal.following({'nav:1': []})), 'xbd');
        final two = goal.adding(page('f'), sources: {'nav:2'});
        expect(ids(two.following({'nav:1': page('bc')})), 'xbcdf');
      });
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
            .adding(const [GoalItem('c', followed: true)], sources: {'nav:1'})
            .removing('b')
            .copyWith(options: {'teacher': 't'}),
      );
      await store.setPlaying('g');
      await Hive.box<String>(HiveGoalStore.boxName).put('goal:bad', '{"id":1');
      await Hive.close();

      final again = await HiveGoalStore.open();
      final goal = again.read().single;
      expect(goal.name, 'G');
      expect(
        [for (final i in goal.items) (i.id, i.seconds, i.followed)],
        [('a', 600, false), ('c', 0, true)],
      );
      expect(goal.removed, {'b'});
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

    test('what is left follows the class being heard', () async {
      await store.save(_goal(['a', 'b']));
      final c = container();
      expect((await status(c)).left, '20 min left');
      final player = c.read(playbackProvider.notifier) as _Player;
      final a = await _Content().getLecture('a');
      player.show(PlaybackState(currentLecture: a, isPlaying: true));
      await status(c);
      player.show(
        PlaybackState(currentLecture: a, position: const Duration(minutes: 4)),
      );
      final paused = await status(c);
      expect(paused.left, '16 min left');
      expect(paused.next?.hint, '6 min left');
    });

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
        queue.leave();
        expect(queue.holds('a'), isFalse, reason: 'another was chosen');
        expect(store.playing, isNull);
        await c.read(playingGoalProvider.notifier).set('g');
        await c.read(goalsProvider.notifier).remove('g');
        expect(queue.holds('a'), isFalse);
      },
    );
  });

  test('a finished goal of a section is unfinished once the section has more, '
      'at launch and while the app is open', () async {
    final user = FakeUserStateDataSource();
    final store = MemoryGoalStore();
    await store.save(
      _goal([]).adding(
        const [GoalItem('a', seconds: 600, followed: true)],
        sources: {'nav:tanya'},
      ),
    );
    await user.markCompleted('a', durationSeconds: 600);
    final section = NotifierProvider<_Section, List<String>>(_Section.new);
    final c = ProviderContainer(
      retry: appRetry,
      overrides: [
        userStateDataSourceProvider.overrideWithValue(user),
        contentDataSourceProvider.overrideWithValue(_Content()),
        playbackProvider.overrideWith(_Player.new),
        ...goalsOverrides(
          store: store,
          classesUnder: (ref) {
            final ids = ref.watch(section);
            return (page) async => page.key == 'nav:tanya'
                ? [for (final id in ids) GoalItem(id, seconds: 600)]
                : throw StateError('$page');
          },
        ),
      ],
    );
    addTearDown(c.dispose);
    GoalStatus? status;
    c.listen(classGoalStatusProvider('g'), (_, now) => status = now.value);

    await pumpEventQueue();
    expect((status!.done, status!.total, status!.finished), (1, 2, false));
    expect(status!.next?.id, 'b');

    await user.markCompleted('b', durationSeconds: 600);
    c.invalidate(completionsListProvider);
    await pumpEventQueue();
    expect(status!.finished, isTrue);

    c.read(section.notifier).state = ['a', 'b', 'c'];
    await pumpEventQueue();
    expect((status!.done, status!.total, status!.finished), (2, 3, false));
    expect(status!.next?.id, 'c');
    expect(store.read().single.items, hasLength(3), reason: 'saved');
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
