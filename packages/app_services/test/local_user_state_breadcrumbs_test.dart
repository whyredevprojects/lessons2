import 'dart:io';

import 'package:app_services/app_services.dart';
import 'package:app_services/hive/hive_adapters.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';

void main() {
  group('LocalUserStateDataSource breadcrumbs', () {
    late Directory tmpDir;
    late Box<FavoriteItem> favoritesBox;
    late Box<RecentItem> recentsBox;
    late Box<PlaybackPositionItem> positionsBox;
    late Box<bool> preferencesBox;
    late LocalUserStateDataSource source;

    setUp(() async {
      tmpDir = await Directory.systemTemp.createTemp('breadcrumbs_test');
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
      if (!Hive.isAdapterRegistered(3)) {
        Hive.registerAdapter(BreadcrumbRefAdapter());
      }
      if (!Hive.isAdapterRegistered(4)) {
        Hive.registerAdapter(BreadcrumbRefTypeAdapter());
      }
      favoritesBox = await Hive.openBox<FavoriteItem>('favorites_t');
      recentsBox = await Hive.openBox<RecentItem>('recents_t');
      positionsBox = await Hive.openBox<PlaybackPositionItem>('positions_t');
      preferencesBox = await Hive.openBox<bool>('preferences_t');
      source = LocalUserStateDataSource.fromBoxes(
        favoritesBox: favoritesBox,
        recentsBox: recentsBox,
        positionsBox: positionsBox,
        preferencesBox: preferencesBox,
      );
    });

    tearDown(() async {
      await favoritesBox.close();
      await recentsBox.close();
      await positionsBox.close();
      await preferencesBox.close();
      await tmpDir.delete(recursive: true);
    });

    test('favorite round-trips its breadcrumb trail through Hive', () async {
      final trail = [
        const BreadcrumbRef(type: BreadcrumbRefType.navigationTag, id: 'torah'),
        const BreadcrumbRef(
          type: BreadcrumbRefType.navigationTag,
          id: 'genesis',
        ),
      ];

      await source.addFavorite(
        const UserTarget.lecture('lec1'),
        'Genesis 1:1',
        breadcrumbs: trail,
      );

      // Close and reopen to ensure the trail is actually persisted on disk
      // rather than just held in memory.
      await favoritesBox.close();
      favoritesBox = await Hive.openBox<FavoriteItem>('favorites_t');
      source = LocalUserStateDataSource.fromBoxes(
        favoritesBox: favoritesBox,
        recentsBox: recentsBox,
        positionsBox: positionsBox,
        preferencesBox: preferencesBox,
      );

      final favorites = await source.getFavorites();
      expect(favorites, hasLength(1));
      expect(favorites.first.breadcrumbs, trail);
    });

    test('recent round-trips its breadcrumb trail through Hive', () async {
      final trail = [
        const BreadcrumbRef(type: BreadcrumbRefType.navigationTag, id: 'torah'),
        const BreadcrumbRef(
          type: BreadcrumbRefType.metaTag,
          id: 'speaker_cohen',
        ),
      ];

      await source.recordRecent(
        const UserTarget.lecture('lec42'),
        'A Lecture',
        breadcrumbs: trail,
      );

      await recentsBox.close();
      recentsBox = await Hive.openBox<RecentItem>('recents_t');
      source = LocalUserStateDataSource.fromBoxes(
        favoritesBox: favoritesBox,
        recentsBox: recentsBox,
        positionsBox: positionsBox,
        preferencesBox: preferencesBox,
      );

      final recents = await source.getRecentItems();
      expect(recents, hasLength(1));
      expect(recents.first.breadcrumbs, trail);
    });

    test('omitted breadcrumbs persist as empty list', () async {
      await source.addFavorite(
        const UserTarget.lecture('lec_no_trail'),
        'Orphan',
      );
      final favorites = await source.getFavorites();
      expect(favorites.single.breadcrumbs, isEmpty);
    });

    test(
      'recording the same recent with a new trail replaces the old trail',
      () async {
        const target = UserTarget.lecture('lec1');
        await source.recordRecent(
          target,
          'L',
          breadcrumbs: [
            const BreadcrumbRef(type: BreadcrumbRefType.navigationTag, id: 'a'),
          ],
        );
        await source.recordRecent(
          target,
          'L',
          breadcrumbs: [
            const BreadcrumbRef(type: BreadcrumbRefType.navigationTag, id: 'b'),
            const BreadcrumbRef(type: BreadcrumbRefType.navigationTag, id: 'c'),
          ],
        );
        final recents = await source.getRecentItems();
        expect(recents.single.breadcrumbs.map((r) => r.id), ['b', 'c']);
      },
    );
  });

  group('BreadcrumbRef conversions', () {
    test('fromTarget / toTarget round-trip all valid variants', () {
      for (final target in const [
        UserTarget.navigationTag('torah'),
        UserTarget.metaTag('speaker_cohen'),
        UserTarget.series('genesis_lectures'),
      ]) {
        expect(BreadcrumbRef.fromTarget(target).toTarget(), target);
      }
    });

    test('fromTarget rejects lecture targets', () {
      expect(
        () => BreadcrumbRef.fromTarget(const UserTarget.lecture('lec1')),
        throwsArgumentError,
      );
    });
  });
}
