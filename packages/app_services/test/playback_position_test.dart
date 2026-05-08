import 'dart:io';

import 'package:app_services/app_services.dart';
import 'package:app_services/hive/hive_adapters.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';

void main() {
  group('LocalUserStateDataSource playback positions', () {
    late Directory tmpDir;
    late Box<FavoriteItem> favoritesBox;
    late Box<RecentItem> recentsBox;
    late Box<PlaybackPositionItem> positionsBox;
    late Box<AppSettings> appSettingsBox;
    late Box<CompletionItem> completionsBox;
    late LocalUserStateDataSource source;

    setUp(() async {
      tmpDir = await Directory.systemTemp.createTemp('playback_pos_test');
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
      favoritesBox = await Hive.openBox<FavoriteItem>('favorites_t');
      recentsBox = await Hive.openBox<RecentItem>('recents_t');
      positionsBox = await Hive.openBox<PlaybackPositionItem>('positions_t');
      appSettingsBox = await Hive.openBox<AppSettings>('app_settings_t');
      completionsBox = await Hive.openBox<CompletionItem>('completions_t');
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

    test('getPlaybackPosition returns null when no entry exists', () async {
      final result = await source.getPlaybackPosition('lec1');
      expect(result, isNull);
    });

    test('savePlaybackPosition then read returns the same position', () async {
      await source.savePlaybackPosition(
        'lec1',
        const Duration(seconds: 42),
        duration: const Duration(minutes: 10),
      );
      final result = await source.getPlaybackPosition('lec1');
      expect(result, isNotNull);
      expect(result!.lectureId, 'lec1');
      expect(result.position, const Duration(seconds: 42));
      expect(result.duration, const Duration(minutes: 10));
    });

    test(
      'savePlaybackPosition overwrites existing entry for the same lecture',
      () async {
        await source.savePlaybackPosition(
          'lec1',
          const Duration(seconds: 10),
          duration: const Duration(minutes: 10),
        );
        await source.savePlaybackPosition(
          'lec1',
          const Duration(seconds: 30),
          duration: const Duration(minutes: 10),
        );
        final result = await source.getPlaybackPosition('lec1');
        expect(result!.position, const Duration(seconds: 30));
      },
    );

    test('positions for different lectures are stored independently', () async {
      await source.savePlaybackPosition(
        'lec1',
        const Duration(seconds: 5),
        duration: const Duration(minutes: 10),
      );
      await source.savePlaybackPosition(
        'lec2',
        const Duration(seconds: 50),
        duration: const Duration(minutes: 10),
      );
      expect(
        (await source.getPlaybackPosition('lec1'))!.position,
        const Duration(seconds: 5),
      );
      expect(
        (await source.getPlaybackPosition('lec2'))!.position,
        const Duration(seconds: 50),
      );
    });

    test('clearPlaybackPosition removes the entry', () async {
      await source.savePlaybackPosition(
        'lec1',
        const Duration(seconds: 12),
        duration: const Duration(minutes: 10),
      );
      await source.clearPlaybackPosition('lec1');
      expect(await source.getPlaybackPosition('lec1'), isNull);
    });

    test('watchPlaybackPosition emits current value then updates', () async {
      await source.savePlaybackPosition(
        'lec1',
        const Duration(seconds: 7),
        duration: const Duration(minutes: 10),
      );

      final emissions = <PlaybackPositionItem?>[];
      final sub = source.watchPlaybackPosition('lec1').listen(emissions.add);

      // Let the initial emission arrive.
      await Future<void>.delayed(Duration.zero);
      expect(emissions.length, 1);
      expect(emissions.first?.position, const Duration(seconds: 7));

      await source.savePlaybackPosition(
        'lec1',
        const Duration(seconds: 19),
        duration: const Duration(minutes: 10),
      );
      await Future<void>.delayed(Duration.zero);
      expect(emissions.last?.position, const Duration(seconds: 19));

      await source.clearPlaybackPosition('lec1');
      await Future<void>.delayed(Duration.zero);
      expect(emissions.last, isNull);

      await sub.cancel();
    });
  });
}
