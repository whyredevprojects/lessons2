import 'dart:io';

import 'package:app_services/app_services.dart';
import 'package:app_services/hive/hive_adapters.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';

void main() {
  group('LocalUserStateDataSource completions', () {
    late Directory tmpDir;
    late Box<FavoriteItem> favoritesBox;
    late Box<RecentItem> recentsBox;
    late Box<PlaybackPositionItem> positionsBox;
    late Box<AppSettings> appSettingsBox;
    late Box<CompletionItem> completionsBox;
    late LocalUserStateDataSource source;

    setUp(() async {
      tmpDir = await Directory.systemTemp.createTemp('completion_test');
      Hive.init(tmpDir.path);
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(FavoriteItemAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(RecentItemAdapter());
      }
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(PlaybackPositionItemAdapter());
      }
      if (!Hive.isAdapterRegistered(CompletionItemAdapter().typeId)) {
        Hive.registerAdapter(CompletionItemAdapter());
      }
      if (!Hive.isAdapterRegistered(AppSettingsAdapter().typeId)) {
        Hive.registerAdapter(AppSettingsAdapter());
      }
      favoritesBox = await Hive.openBox<FavoriteItem>('favorites_ct');
      recentsBox = await Hive.openBox<RecentItem>('recents_ct');
      positionsBox = await Hive.openBox<PlaybackPositionItem>('positions_ct');
      appSettingsBox = await Hive.openBox<AppSettings>('app_settings_ct');
      completionsBox = await Hive.openBox<CompletionItem>('completions_ct');
      source = LocalUserStateDataSource.fromBoxes(
        favoritesBox: favoritesBox,
        recentsBox: recentsBox,
        positionsBox: positionsBox,
        appSettingsBox: appSettingsBox,
        completionsBox: completionsBox,
      );
    });

    tearDown(() async {
      await favoritesBox.close();
      await recentsBox.close();
      await positionsBox.close();
      await appSettingsBox.close();
      await completionsBox.close();
      await tmpDir.delete(recursive: true);
    });

    test('isCompleted returns false when no entry exists', () async {
      expect(await source.isCompleted('lec1'), isFalse);
    });

    test('markCompleted then isCompleted returns true', () async {
      await source.markCompleted('lec1', durationSeconds: 300);
      expect(await source.isCompleted('lec1'), isTrue);
    });

    test('markCompleted is idempotent — second call is a no-op', () async {
      await source.markCompleted('lec1', durationSeconds: 300);
      final first = (await source.getCompletions()).first;
      await source.markCompleted('lec1', durationSeconds: 9999);
      final after = (await source.getCompletions()).first;
      expect(after.completedAt, equals(first.completedAt));
      expect(after.durationSeconds, equals(300));
    });

    test('markUncompleted removes the entry', () async {
      await source.markCompleted('lec1', durationSeconds: 0);
      await source.markUncompleted('lec1');
      expect(await source.isCompleted('lec1'), isFalse);
    });

    test('getCompletions returns all completed lectures', () async {
      await source.markCompleted('lec1', durationSeconds: 0);
      await source.markCompleted('lec2', durationSeconds: 0);
      final completions = await source.getCompletions();
      expect(
        completions.map((c) => c.lectureId),
        containsAll(['lec1', 'lec2']),
      );
    });

    test('resetCompletions deletes only listed IDs', () async {
      await source.markCompleted('lec1', durationSeconds: 0);
      await source.markCompleted('lec2', durationSeconds: 0);
      await source.markCompleted('lec3', durationSeconds: 0);
      await source.resetCompletions(['lec1', 'lec2']);
      expect(await source.isCompleted('lec1'), isFalse);
      expect(await source.isCompleted('lec2'), isFalse);
      expect(await source.isCompleted('lec3'), isTrue);
    });

    test(
      'watchCompleted emits initial state then updates on mark/unmark',
      () async {
        final emissions = <bool>[];
        final sub = source.watchCompleted('lec1').listen(emissions.add);
        addTearDown(sub.cancel);
        await pumpEventQueue();
        await source.markCompleted('lec1', durationSeconds: 0);
        await pumpEventQueue();
        await source.markUncompleted('lec1');
        await pumpEventQueue();
        expect(emissions, [false, true, false]);
      },
    );

    test(
      'watchCompletions emits list, updates on mark, and updates on unmark',
      () async {
        final emissions = <List<CompletionItem>>[];
        final sub = source.watchCompletions().listen(emissions.add);
        addTearDown(sub.cancel);
        await pumpEventQueue();
        await source.markCompleted('lec1', durationSeconds: 0);
        await pumpEventQueue();
        await source.markUncompleted('lec1');
        await pumpEventQueue();
        expect(emissions, [
          isEmpty,
          predicate<List<CompletionItem>>(
            (items) => items.length == 1 && items.first.lectureId == 'lec1',
            'has only lec1',
          ),
          isEmpty,
        ]);
      },
    );
  });

  group('CompletionEngine', () {
    test('completionPercent returns 0.0 for empty list', () {
      expect(CompletionEngine.completionPercent([], {}), 0.0);
    });

    test('completionPercent returns correct fraction', () {
      expect(
        CompletionEngine.completionPercent(['a', 'b', 'c', 'd'], {'a', 'c'}),
        0.5,
      );
    });

    test('completionPercent returns 1.0 when all completed', () {
      expect(
        CompletionEngine.completionPercent(['a', 'b'], {'a', 'b', 'c'}),
        1.0,
      );
    });

    test('completionPercent ignores completed IDs not in allLectureIds', () {
      expect(CompletionEngine.completionPercent(['a'], {'b', 'c'}), 0.0);
    });

    test('totalCompletedLectureLength returns zero for empty list', () {
      expect(CompletionEngine.totalCompletedLectureLength([]), Duration.zero);
    });

    test('totalCompletedLectureLength sums durationSeconds across items', () {
      final items = [
        CompletionItem(
          lectureId: 'a',
          completedAt: DateTime(2025),
          durationSeconds: 300,
        ),
        CompletionItem(
          lectureId: 'b',
          completedAt: DateTime(2025),
          durationSeconds: 600,
        ),
      ];
      expect(
        CompletionEngine.totalCompletedLectureLength(items),
        const Duration(seconds: 900),
      );
    });

    test('nextUnplayed returns first lecture not in completed set', () {
      final lectures = [
        const Lecture(id: 'a', title: 'A', durationSeconds: 0),
        const Lecture(id: 'b', title: 'B', durationSeconds: 0),
        const Lecture(id: 'c', title: 'C', durationSeconds: 0),
      ];
      expect(CompletionEngine.nextUnplayed(lectures, {'a'})?.id, 'b');
    });

    test('nextUnplayed returns null when all completed', () {
      final lectures = [
        const Lecture(id: 'a', title: 'A', durationSeconds: 0),
        const Lecture(id: 'b', title: 'B', durationSeconds: 0),
      ];
      expect(CompletionEngine.nextUnplayed(lectures, {'a', 'b'}), isNull);
    });

    test('nextUnplayed returns null for empty list', () {
      expect(CompletionEngine.nextUnplayed(const [], const {}), isNull);
    });

    test('nextUnplayed returns first lecture when nothing completed', () {
      final lectures = [
        const Lecture(id: 'a', title: 'A', durationSeconds: 0),
        const Lecture(id: 'b', title: 'B', durationSeconds: 0),
      ];
      expect(CompletionEngine.nextUnplayed(lectures, const {})?.id, 'a');
    });
  });
}
