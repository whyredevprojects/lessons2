# CLAUDE.md — packages/data_models

The shared vocabulary for the entire workspace. Every other package depends on
this one; this package depends on nothing from the workspace.

## Responsibilities

- Define the immutable data types the app passes around: lectures, series,
  navigation tags, meta tags, resources, media representations, and user-state
  items.
- Declare the `ContentDataSource` abstract interface that content backends
  (mock or real) implement.
- Provide JSON serialisation (via `json_serializable`) for every type so
  models can be cached as JSON strings and decoded back.

This package has **no Flutter dependency** — it's plain Dart plus
`freezed_annotation` and `json_annotation`. Its tests use `flutter_test` as a
dev dependency (run them with `flutter test`) because `package:test` can't
resolve alongside the codegen stack under Flutter's pinned `test_api`. That
dependency is dev-only, so consumers still get no Flutter from this package.

## Library entry point

`lib/data_models.dart` re-exports everything. Consumers always import
`package:data_models/data_models.dart` and never reach into `src/`.

## Types

Content types:

- `Lecture` — single audio lecture, with `representations` (playable media)
  and `resources` (PDF / web links).
  - Which representation is played and downloaded is decided in one place,
    the extension in `lecture_media.dart`; use it rather than picking from
    `representations` directly. `playableMedia` is the original and answers
    "can this play at all"; `mediaFor(version)` is the file for a listener
    who prefers a `MediaRepresentation.version`. Versions run to the same
    clock.
  - **`durationSeconds` is always populated** (non-zero) for valid content. Code may rely on this — never null/zero in real data; tests use 0 only as a placeholder.
- `Series` — an ordered collection of lectures (`lectureRefs` are lecture IDs).
- `NavigationTag` — a navigable category; has a single optional `parentId`
  and an `int displayOrder` that positions it among its siblings. The content
  graph is a tree, not a DAG.
- `Lecture`, `Series`, `NavigationTag` and `TopLevelItem` carry a literal
  `extra` flag: reachable, but not offered by default (shown behind a
  "More" group). It is set on the marked item only and never stamped on
  descendants; "effectively extra" (an ancestor is marked) is derived in
  `app_core`. `NavigationChild.extra` reads the wrapped item's flag.
- `MetaTag` — non-navigational metadata (speaker, topic, …).
- `MediaRepresentation` — `{ id, url, type }` pairing an audio/video source
  with a media type string (`'audio'`, `'video'`, …).
- `Resource` — `{ id, title, url }` downloadable/linkable companion material.
- `NavigationChild` — sealed union of `SubTagChild | LectureChild |
  SeriesChild | MetaTagChild`; what `ContentDataSource.getChildren(target)` returns.
- `NavigationCrumb` — `{ title, target: NavigationChild }`, used to render
  breadcrumb trails.
- `HomeData` + `TopLevelItem` + `TopLevelTarget` — the home screen feed.
- `ContentArea` — a part of the catalog to choose from (one language's
  classes, say): a named set of home tiles in `HomeData.areas`, never a
  separate catalog. All areas share one content tree, so a saved id resolves
  whichever area is chosen. Which area shows, and "every tile", are decided
  in `home_areas.dart`.
- `TopLevelTarget` is a sealed union of `NavigationTagTarget | MetaTagTarget`.

User state types (stored in Hive by `app_services`):

- `UserTarget` — sealed union of `lecture | series | navigationTag | metaTag`.
  The `key` getter returns a stable `"<prefix>:<id>"` string (`"lecture:lec1"`);
  `UserTarget.parseKey` inverts that. This is the Hive key for favorites and
  recents.
- `FavoriteItem` — `{ targetKey, title, savedAt }`. The convenience
  `FavoriteItem.of(target: ..., title: ..., savedAt: ...)`
  encodes the target via its `key`; the `target` getter decodes it back.
  Breadcrumbs are derived at display time by walking the `parentId` chain —
  they are not persisted.
- `RecentItem` — same shape as `FavoriteItem` with `playedAt` instead of
  `savedAt`.
- `PlaybackPositionItem` — `{ lectureId, position, duration?, updatedAt }`.
  Per-lecture resume position, keyed by plain `lectureId` (not `UserTarget.key`)
  since only lectures have playback positions.

Interface:

- `ContentDataSource` — abstract interface with `getHomeData`, `getChildren(UserTarget)`,
  `resolveTags(List<UserTarget>)`, `getLecture`, `getSeries`, `getSeriesLectures`,
  `getNavigationTag`, `getMetaTag`. Implemented by `MockContentDataSource`
  (in `data_mock`) and decorated by `CachingContentDataSource` (in
  `app_services`). Id-based lookups throw `ContentNotFoundException` when
  the id does not resolve — UI surfaces match on this to offer prune
  actions for stale favorites/recents.

- `ContentNotFoundException` — thrown by every `ContentDataSource`
  implementation when an id-based lookup misses. Carries `{ kind, id }`.

## Code generation

Every `*.dart` file in `lib/src/` has a corresponding `*.freezed.dart`, and
most also have a `*.g.dart` (for JSON). When you add a field or a new model,
re-run `melos run build_runner` from the repo root.

`user_state.dart` intentionally only has a `.freezed.dart` (no `.g.dart`)
because `FavoriteItem`, `RecentItem`, and `PlaybackPositionItem` are persisted
directly as Hive objects — JSON serialisation lives one layer up in
`app_services`.

## Adding a new model

1. Create `lib/src/<name>.dart` with `part '<name>.freezed.dart';` and
   `part '<name>.g.dart';` if it needs JSON.
2. Run `melos run build_runner` to generate files.
3. Export it from `lib/data_models.dart`.
4. Update this file if the new type plays a significant role.

## Do not

- Add Flutter / Riverpod / Hive imports here. This package must stay Flutter-
  free so it can be used in tests, tools, and server code.
- Put behaviour here. Keep the types plain data (small shared rules over
  them, like `playableMedia`, are the exception).

## Keeping docs in sync

Update this `CLAUDE.md` and the sibling `README.md` whenever the public model
surface changes — especially when changing field names, adding new
top-level types, or modifying the `ContentDataSource` interface (which affects
every implementor).
