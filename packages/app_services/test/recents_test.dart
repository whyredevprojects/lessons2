import 'dart:io';

import 'package:app_services/app_services.dart';
import 'package:app_services/hive/hive_adapters.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';

void main() {
  group('LocalUserStateDataSource recents', () {
    late Directory tmpDir;
    late Box<FavoriteItem> favoritesBox;
    late Box<RecentItem> recentsBox;
    late Box<PlaybackPositionItem> positionsBox;
    late Box<AppSettings> appSettingsBox;
    late Box<CompletionItem> completionsBox;
    late LocalUserStateDataSource source;

    setUp(() async {
      tmpDir = await Directory.systemTemp.createTemp('recents_test');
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
      favoritesBox = await Hive.openBox<FavoriteItem>('favorites_rt');
      recentsBox = await Hive.openBox<RecentItem>('recents_rt');
      positionsBox = await Hive.openBox<PlaybackPositionItem>('positions_rt');
      appSettingsBox = await Hive.openBox<AppSettings>('app_settings_rt');
      completionsBox = await Hive.openBox<CompletionItem>('completions_rt');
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

    test('removeRecent deletes the entry for the target', () async {
      const target = UserTarget.lecture('lec1');
      await source.recordRecent(target, 'Lecture 1');
      expect((await source.getRecentItems()).length, 1);
      await source.removeRecent(target);
      expect(await source.getRecentItems(), isEmpty);
    });

    test('removeRecent on a missing target is a no-op', () async {
      await source.removeRecent(const UserTarget.lecture('missing'));
      expect(await source.getRecentItems(), isEmpty);
    });

    test('one played again is once, at the top', () async {
      for (final id in ['a', 'b', 'a']) {
        await source.recordRecent(UserTarget.lecture(id), id);
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(
        [for (final r in await source.getRecentItems()) r.title],
        ['a', 'b'],
      );
    });

    test('past its capacity the oldest goes, whatever its key', () async {
      await source.recordRecent(const UserTarget.lecture('zzz'), 'Oldest');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      for (var i = 0; i < 200; i++) {
        final id = 'a${'$i'.padLeft(3, '0')}';
        await source.recordRecent(UserTarget.lecture(id), id);
      }
      final kept = {for (final r in await source.getRecentItems()) r.targetKey};
      expect(kept, hasLength(200));
      expect(kept, isNot(contains(const UserTarget.lecture('zzz').key)));
      expect(kept, contains(const UserTarget.lecture('a000').key));
    });

    test('watchRecent emits true after record, false after remove, '
        'and is unaffected by writes to other targets', () async {
      const target = UserTarget.lecture('lec1');
      const other = UserTarget.lecture('lec2');
      final emissions = <bool>[];
      final sub = source.watchRecent(target).listen(emissions.add);
      addTearDown(sub.cancel);

      await pumpEventQueue();
      await source.recordRecent(target, 'Lecture 1');
      await pumpEventQueue();
      await source.recordRecent(other, 'Lecture 2'); // unrelated write
      await pumpEventQueue();
      await source.removeRecent(target);
      await pumpEventQueue();

      // .distinct() must suppress the unrelated write between true and false.
      expect(emissions, [false, true, false]);
    });
  });
}
