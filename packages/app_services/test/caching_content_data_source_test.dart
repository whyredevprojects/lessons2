import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CachingContentDataSource', () {
    late _FakeClock clock;
    late _CountingDataSource delegate;

    setUp(() {
      clock = _FakeClock();
      delegate = _CountingDataSource();
    });

    CachingContentDataSource buildSource({bool refreshWithStale = false}) =>
        CachingContentDataSource(
          delegate,
          storage: InMemoryCacheStorage(),
          options: CacheOptions(
            expiration: const Duration(minutes: 5),
            refreshWithStale: refreshWithStale,
          ),
          clock: () => clock.now,
        );

    test('first call fetches from delegate', () async {
      final source = buildSource();
      await source.getHomeData();
      expect(delegate.homeDataCallCount, 1);
    });

    test(
      'repeated calls within TTL return cached value without re-fetching',
      () async {
        final source = buildSource();
        await source.getHomeData();
        await source.getHomeData();
        await source.getHomeData();
        expect(delegate.homeDataCallCount, 1);
      },
    );

    test('re-fetches after TTL expires', () async {
      final source = buildSource();
      await source.getHomeData();
      clock.advance(const Duration(minutes: 6));
      await source.getHomeData();
      expect(delegate.homeDataCallCount, 2);
    });

    test('uses separate cache keys per argument', () async {
      final source = buildSource();
      await source.getLecture('a');
      await source.getLecture('b');
      await source.getLecture('a'); // cache hit for 'a'
      expect(delegate.lectureCallCount, 2);
    });

    test('clearCache forces re-fetch on next call', () async {
      final source = buildSource();
      await source.getHomeData();
      await source.clearCache();
      await source.getHomeData();
      expect(delegate.homeDataCallCount, 2);
    });

    test('invalidate removes a single entry without clearing others', () async {
      final source = buildSource();
      await source.getHomeData();
      await source.getLecture('x');
      await source.invalidate('getHomeData');
      await source.getHomeData(); // re-fetched
      await source.getLecture('x'); // still cached
      expect(delegate.homeDataCallCount, 2);
      expect(delegate.lectureCallCount, 1);
    });

    group('stale-while-revalidate', () {
      test('returns stale value immediately when TTL has expired', () async {
        final source = buildSource(refreshWithStale: true);
        await source.getHomeData(); // prime cache
        await source.getHomeData(); // this should use the cache
        expect(delegate.homeDataCallCount, 1);
        clock.advance(const Duration(minutes: 6)); // expire

        final result = await source.getHomeData();
        // Stale value returned; background refresh not yet complete.
        expect(result, isA<HomeData>());
        expect(delegate.homeDataCallCount, 2);
      });

      test('background refresh completes after stale return', () async {
        final source = buildSource(refreshWithStale: true);
        await source.getHomeData();
        clock.advance(const Duration(minutes: 6));

        await source.getHomeData(); // triggers background refresh
        await Future<void>.delayed(Duration.zero); // let background complete
        expect(delegate.homeDataCallCount, 2);
      });

      test(
        'subsequent call after refresh gets fresh value without fetching',
        () async {
          final source = buildSource(refreshWithStale: true);
          await source.getHomeData();
          clock.advance(const Duration(minutes: 6));

          await source.getHomeData(); // stale + background refresh
          await Future<void>.delayed(Duration.zero); // background completes

          // Cache is now fresh; no new fetch should happen.
          await source.getHomeData();
          expect(delegate.homeDataCallCount, 2);
        },
      );
    });

    group('NavigationChild round-trip', () {
      test('getChildren caches and returns correct types', () async {
        final source = buildSource();
        final target = UserTarget.navigationTag('tag1');
        final result = await source.getChildren(target);
        await source.getChildren(target); // cache hit
        expect(delegate.childrenCallCount, 1);
        expect(result, isA<List<NavigationChild>>());
      });
    });
  });

  group('InMemoryCacheStorage', () {
    test('read returns null for missing key', () async {
      final storage = InMemoryCacheStorage();
      expect(await storage.read('missing'), isNull);
    });

    test('write then read returns same record', () async {
      final storage = InMemoryCacheStorage();
      final now = DateTime(2024);
      final record = CacheRecord(serialized: '{"id":"1"}', cachedAt: now);
      await storage.write('k', record);
      final got = await storage.read('k');
      expect(got?.cachedAt, now);
      expect(got?.serialized, '{"id":"1"}');
    });

    test('delete removes the entry', () async {
      final storage = InMemoryCacheStorage();
      await storage.write(
        'k',
        CacheRecord(serialized: '"x"', cachedAt: DateTime.now()),
      );
      await storage.delete('k');
      expect(await storage.read('k'), isNull);
    });

    test('clear removes all entries', () async {
      final storage = InMemoryCacheStorage();
      await storage.write(
        'a',
        CacheRecord(serialized: '"x"', cachedAt: DateTime.now()),
      );
      await storage.write(
        'b',
        CacheRecord(serialized: '"y"', cachedAt: DateTime.now()),
      );
      await storage.clear();
      expect(await storage.read('a'), isNull);
      expect(await storage.read('b'), isNull);
    });
  });
}

// ---------------------------------------------------------------------------
// Test helpers
// ---------------------------------------------------------------------------

class _FakeClock {
  DateTime now = DateTime(2024, 1, 1);
  void advance(Duration d) => now = now.add(d);
}

class _CountingDataSource implements ContentDataSource {
  int homeDataCallCount = 0;
  int lectureCallCount = 0;
  int childrenCallCount = 0;

  @override
  Future<HomeData> getHomeData() async {
    homeDataCallCount++;
    return const HomeData();
  }

  @override
  Future<Lecture> getLecture(String lectureId) async {
    lectureCallCount++;
    return Lecture(id: lectureId, title: 'Test', durationSeconds: 0);
  }

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) async {
    childrenCallCount++;
    return [];
  }

  @override
  Future<List<NavigationCrumb>> resolveTags(List<UserTarget> targets) async =>
      [];

  @override
  Future<Series> getSeries(String seriesId) async => throw UnimplementedError();

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) async => [];

  @override
  Future<NavigationTag> getNavigationTag(String id) async =>
      throw UnimplementedError();

  @override
  Future<MetaTag> getMetaTag(String id) async => throw UnimplementedError();
}
