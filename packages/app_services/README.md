# app_services

Cross-cutting Flutter services used by the `lecture_app` workspace.

Two things live here:

1. **Caching** for any `ContentDataSource` via `CachingContentDataSource`,
   backed by a pluggable `CacheStorage` (in-memory or Hive).
2. **Local user state** (favorites + recents + playback positions) via
   `LocalUserStateDataSource`, a Hive-backed implementation of the
   `UserStateDataSource` interface.

## Caching example

```dart
import 'package:app_services/app_services.dart';
import 'package:hive_ce/hive_ce.dart';

final box = await Hive.openBox<String>('content_cache');

final source = CachingContentDataSource(
  realBackend, // any ContentDataSource
  storage: HiveCacheStorage(box),
  options: const CacheOptions(
    expiration: Duration(minutes: 5),
    refreshWithStale: true,
  ),
);

final home = await source.getHomeData();      // fetches + caches
final again = await source.getHomeData();     // served from cache
await source.clearCache();                    // forget everything
```

Swap `HiveCacheStorage` for `InMemoryCacheStorage` if persistence across
launches isn't needed.

## User state example

```dart
final users = await LocalUserStateDataSource.init();

await users.addFavorite(UserTarget.lecture('lec1'), 'In the Beginning');
final favs = await users.getFavorites();       // newest first
users.watchFavorites().listen((list) { ... });  // live updates
```

Favorites are keyed by `UserTarget.key`, so the same `UserTarget` always
reads/writes the same entry. Recents are capped at 30 entries and record the
most recent play on top.

Per-lecture resume positions are stored in a third box keyed by plain
`lectureId`:

```dart
await users.savePlaybackPosition(
  'lec1',
  const Duration(seconds: 42),
  duration: const Duration(minutes: 10),
);
final saved = await users.getPlaybackPosition('lec1');  // PlaybackPositionItem?
users.watchPlaybackPosition('lec1').listen((item) { ... });
await users.clearPlaybackPosition('lec1');              // e.g. on completion
```

## Code generation

Hive adapters are generated from `lib/hive/hive_adapters.dart`. After editing
the `@GenerateAdapters` list (or the `FavoriteItem` / `RecentItem` /
`PlaybackPositionItem` fields in `data_models`), run:

```sh
melos run build_runner
```

## Tests

```sh
flutter test
```

`test/caching_content_data_source_test.dart` exercises TTL, stale-while-
revalidate, per-argument keys, and invalidation using an in-memory storage
and a fake clock.
