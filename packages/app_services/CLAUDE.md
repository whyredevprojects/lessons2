# CLAUDE.md — packages/app_services

Cross-cutting services that sit between `data_models` and `app_core`:

1. A caching decorator (`CachingContentDataSource`) for any
   `ContentDataSource`.
2. A Hive-backed local implementation of `UserStateDataSource` for favorites,
   recents, and per-lecture playback positions.

Nothing UI-facing lives here. Providers that wrap these services live in
`app_core`.

## Public API (`lib/app_services.dart`)

- `CacheOptions`, `CacheRecord`, `CacheStorage`, `CachingContentDataSource`
- `HiveCacheStorage`, `InMemoryCacheStorage`
- `UserStateDataSource` interface and `LocalUserStateDataSource`

## Caching layer

### `CacheStorage`
Simple key/value contract: `read`, `write`, `delete`, `clear`. Values are
wrapped in `CacheRecord { serialized: String, cachedAt: DateTime }`.

Two implementations ship:

- `InMemoryCacheStorage` — a plain `Map`. Lost on restart.
- `HiveCacheStorage` — wraps a `Box<String>` and serialises
  `{ "s": <json>, "at": <iso8601> }`.

### `CacheOptions`
- `expiration` — TTL for a cached value.
- `refreshWithStale` — if true, stale values are returned immediately while a
  background fetch refreshes the cache (stale-while-revalidate).

### `CachingContentDataSource`
Decorator over a delegate `ContentDataSource`. Each public method maps to a
`_cached(key, fetch, encode, decode)` call with a stable key string (e.g.
`'getLecture:$lectureId'`, `'getChildren:nav:torah'`, `'resolveTags:nav:torah,meta:speaker_cohen'`).
Keys use `UserTarget.key` for unambiguous namespacing. Encode/decode
round-trips through the model's `toJson` / `fromJson`.

Includes `clearCache()` and `invalidate(key)` for cache management.

The constructor accepts an optional `clock` parameter for deterministic tests.

## User-state layer

### `UserStateDataSource` (interface)
Favorites + recents + playback positions + app settings. Watchers use
Hive's `box.watch()` stream mapped to `toList()` with `.distinct()` to avoid
redundant emissions. Per-target boolean watchers (`watchFavorite(target)`,
`watchRecent(target)`) layer `.distinct()` on top of the list watcher so a
write to an unrelated entry never re-emits. Per-lecture position watchers use
`box.watch(key: lectureId)` so consumers only receive events for a single
lecture. App-wide settings (start destination, `autoplayNext`, appearance, …) are exposed
as a single `AppSettings` value with `appSettings` (sync read),
`updateAppSettings` (full-record replace), and `watchAppSettings` (stream).

### `LocalUserStateDataSource`
- Private constructor; always instantiate via `LocalUserStateDataSource.init()`
  (async). That method calls `Hive.initFlutter()`, registers the generated
  adapters, and opens the `'favorites_v2'`, `'recents_v2'`,
  `'playback_positions'`, `'app_settings'`, and `'completions'` boxes. The
  `_v2` suffix on favorites/recents marks the post-breadcrumb-removal schema;
  the original `'favorites'` / `'recents'` boxes are abandoned (see the
  `TODO(migration)` note in the source). The `'app_settings'` box is a
  `Box<AppSettings>` keyed by a single `'current'` entry.
- A `@visibleForTesting` factory `LocalUserStateDataSource.fromBoxes(...)`
  lets tests inject pre-opened boxes without going through
  `Hive.initFlutter()`.
- Favorites are keyed by `UserTarget.key` (`"lecture:lec1"`, …). Order is
  newest first (`savedAt` descending).
- Recents cap at 30 entries (`_recentsCapacity`). `recordRecent` deletes the
  existing entry for the target before re-inserting it so the most recent is
  always at the tail. When the box exceeds 30, the oldest entry (`deleteAt(0)`)
  is dropped.
- Playback positions are keyed by plain `lectureId` (no `UserTarget` prefix).
  `savePlaybackPosition` overwrites any existing entry; `clearPlaybackPosition`
  removes it. `PlaybackNotifier` (in `app_core`) clears the entry when a
  lecture reaches `ProcessingState.completed`.
- There is a `TODO(migration)` note: users upgrading from an older
  `Box<String>` JSON format will lose data. Handle before production release.

## Hive adapter generation

`lib/hive/hive_adapters.dart` declares the adapter specs:

```dart
@GenerateAdapters([
  AdapterSpec<FavoriteItem>(),
  AdapterSpec<RecentItem>(),
  AdapterSpec<PlaybackPositionItem>(),
  AdapterSpec<CompletionItem>(),
  AdapterSpec<AppSettings>(),
], firstTypeId: 0)
```

This generates `hive_adapters.g.dart` and `hive_registrar.g.dart`. Run
`melos run build_runner` after changing the specs.

> ⚠️ Hive type IDs are part of the on-disk format. If you add new types,
> append them; never renumber existing ones without writing a migration.

## Tests

`test/caching_content_data_source_test.dart` covers:

- Delegate is called once within TTL.
- Re-fetch after TTL expiration.
- Per-argument cache keys.
- `clearCache` / `invalidate`.
- Stale-while-revalidate behaviour.

Uses a fake clock and a counting delegate — no real `ContentDataSource`
implementation is required.

## Wiring

`app_core`'s `infrastructure_providers.dart` exposes:

- `contentDataSourceProvider` — meant to be overridden with a
  `CachingContentDataSource` (or any `ContentDataSource`) at app startup.
- `userStateDataSourceProvider` — meant to be overridden with the initialised
  `LocalUserStateDataSource`.

Both providers throw `UnimplementedError` when used without an override, which
is intentional: the demo app constructs the concrete instances.

## Keeping docs in sync

When the cache key format changes, the storage contract changes, the
Hive schema changes, or the `UserStateDataSource` interface grows, update this
file and the sibling `README.md`.
