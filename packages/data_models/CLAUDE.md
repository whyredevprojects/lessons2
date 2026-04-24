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
`freezed_annotation` and `json_annotation`.

## Library entry point

`lib/data_models.dart` re-exports everything. Consumers always import
`package:data_models/data_models.dart` and never reach into `src/`.

## Types

Content types:

- `Lecture` — single audio lecture, with `representations` (playable media)
  and `resources` (PDF / web links).
- `Series` — an ordered collection of lectures (`lectureRefs` are lecture IDs).
- `NavigationTag` — a navigable category; may point at one or more parents
  via `parentRefs` (`ParentRef { parentId, displayOrder }`), so the tag graph
  is a DAG rather than a tree.
- `MetaTag` — non-navigational metadata (speaker, topic, …).
- `MediaRepresentation` — `{ id, url, type }` pairing an audio/video source
  with a media type string (`'audio'`, `'video'`, …).
- `Resource` — `{ id, title, url }` downloadable/linkable companion material.
- `ParentRef` — `{ parentId, displayOrder }`, used wherever a child needs to
  be positioned under a parent tag.
- `NavigationChild` — sealed union of `SubTagChild | LectureChild |
  SeriesChild | MetaTagChild`; what `ContentDataSource.getChildren(target)` returns.
- `NavigationCrumb` — `{ title, target: NavigationChild }`, used to render
  breadcrumb trails.
- `HomeData` + `TopLevelItem` + `TopLevelTarget` — the home screen feed.
- `TopLevelTarget` is a sealed union of `NavigationTagTarget | MetaTagTarget`.

User state types (stored in Hive by `app_services`):

- `UserTarget` — sealed union of `lecture | series | navigationTag | metaTag`.
  The `key` getter returns a stable `"<prefix>:<id>"` string (`"lecture:lec1"`);
  `UserTarget.parseKey` inverts that. This is the Hive key for favorites and
  recents.
- `FavoriteItem` — `{ targetKey, title, savedAt, breadcrumbs }`. The convenience
  `FavoriteItem.of(target: ..., title: ..., savedAt: ..., breadcrumbs: ...)`
  encodes the target via its `key`; the `target` getter decodes it back. The
  `breadcrumbs` field captures the navigation trail the user took to reach
  this item so it can be re-rendered when the favorite is tapped.
- `RecentItem` — same shape as `FavoriteItem` with `playedAt` instead of
  `savedAt`.
- `BreadcrumbRef` — flat `{ type, id }` pair (plus a `BreadcrumbRefType` enum
  covering `navigationTag`, `metaTag`, `series`). Persisted alongside
  favorites and recents to remember the trail. Deliberately kept separate
  from the `UserTarget` sealed union so the on-disk shape does not depend on
  that union. `BreadcrumbRef.fromTarget` / `toTarget` bridge the two.
- `PlaybackPositionItem` — `{ lectureId, position, duration?, updatedAt }`.
  Per-lecture resume position, keyed by plain `lectureId` (not `UserTarget.key`)
  since only lectures have playback positions.

Interface:

- `ContentDataSource` — abstract interface with `getHomeData`, `getChildren(UserTarget)`,
  `resolveTags(List<UserTarget>)`, `getLecture`, `getSeries`, `getSeriesLectures`. Implemented
  by `MockContentDataSource` (in `data_mock`) and decorated by
  `CachingContentDataSource` (in `app_services`).

## Code generation

Every `*.dart` file in `lib/src/` has a corresponding `*.freezed.dart`, and
most also have a `*.g.dart` (for JSON). When you add a field or a new model,
re-run `melos run build_runner` from the repo root.

`user_state.dart` intentionally only has a `.freezed.dart` (no `.g.dart`)
because `FavoriteItem` / `RecentItem` / `PlaybackPositionItem` are persisted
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
- Put behaviour here. Keep the types plain data.

## Keeping docs in sync

Update this `CLAUDE.md` and the sibling `README.md` whenever the public model
surface changes — especially when changing field names, adding new
top-level types, or modifying the `ContentDataSource` interface (which affects
every implementor).
