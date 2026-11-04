# CLAUDE.md — packages/app_shell

The lecture-library shell: the `GoRouter` configuration, the page-level
widgets that stitch `ui` screens to providers, and the scaffold (tabs, mini
player). It is built for a teacher's large catalog browsed by category →
series → class. The providers, playback and persistence it uses live in
[`app_core`](../app_core/CLAUDE.md); read that first for anything stateful.

## Public API (`lib/app_shell.dart` and `lib/app_shell_testing.dart`)

`lib/app_shell.dart` exports `appRouterProvider` and re-exports
`package:app_core/app_core.dart`, so apps on this shell need one import.
`lib/app_shell_testing.dart` re-exports `app_core_testing` (test-only).

The persisted start destination (`AppSettings.startDestination`) is a
`NavDestination` name; the router resolves it with `NavDestination.byName`,
falling back to `home`. The scaffold asks app_core to restore the last
class (paused) on start.

## Widgets

### `src/widgets/main_scaffold.dart` + `src/widgets/nav_destination.dart`
`MainScaffold` is the app-wide scaffold every page body sits inside. It owns:

- Active nav index derivation from the `PageId` provided by each page.
- `MiniPlayer` wiring — shown when `playbackState.currentLecture` is non-null
  and `suppressMiniPlayer` is false.
- The long-press handler that opens the "Set start screen" dialog.

Pages wrap their body in `MainScaffold` rather than reading `playbackProvider`
themselves. `LecturePage` sets `suppressMiniPlayer: true` when the current
playback is for the same lecture being viewed.

**`NavDestination`** (in `nav_destination.dart`) is the single source of truth
for top-level nav presentation and routing — it pairs each tab's index,
route, display name, icon, selected icon, and test key in one enum.
`MainScaffold` materialises the `AppScaffold.tabs` list from
`NavDestination.values`; the router uses `NavDestination.byName(...).route`
to resolve the persisted start-destination string back to a route, falling
back to `home` for unknown values.

**`PageId`** identifies each route and carries:
- `destination` — the `NavDestination` for bottom-nav highlighting.
- `isTabRoot` — whether this page is the root of its tab.

## Router (`lib/src/router/app_router.dart`)

`appRouterProvider` returns a `GoRouter` with flat, typed routes:

- `/` — `HomePage`
- `/recents` — utility page (`/settings/downloads` redirects to Downloads)
- `/lecture/:lectureId` — `LecturePage`
- `/series/:seriesId` — `SeriesPage`
- `/nav/:tagId` — `NavigationTagPage`
- `/meta/:metaId` — `MetaTagPage`
- `/favorites` — `FavoritesPage`

**Downloads** (`/downloads`, `downloads_route.dart`) is a top-level route
beside the shell route, not in a branch, so it opens over the tabs full
screen and Back returns to the page it was opened from. Every shell mounts
it the same way. Its child route holds the automatic-downloads settings,
opened from a row at the top of the page; automatic downloads themselves
never appear on it (app_core hides them).

**Every shell mounts app_core's `PlaybackSessionHost` around its scaffold**
(it restores the last class and keeps automatic downloads alive).

Breadcrumbs are derived from the destination's `parentId` chain by
`breadcrumbsProvider`, so URLs are simple and stateless. See
`lib/src/router/navigation_utils.dart` for the helpers that build URLs and
invoke `GoRouter.push`.

### `src/widgets/download_actions.dart`
The download bindings every shell shares: the Downloads app-bar action
(on every page, both shells), the per-class download button, the bar that
downloads a group of classes (confirming and capping through app_core's
bulk helpers), and the remove confirmation. Sections offer their direct
classes only, and say so when they also have sub-sections or series.

## Pages (`lib/src/pages/`)

One page per route. Each page is a `ConsumerWidget` that:

- Reads the providers it needs.
- Adapts the data into props for the corresponding screen in `ui`.
- Converts screen callbacks into Riverpod mutations and `GoRouter` navigation
  (`context.go` / `context.push`).
- Wraps its body in `MainScaffold`, which owns `MiniPlayer` wiring and
  bottom-nav routing.

`LecturePage` sets `suppressMiniPlayer: true` on `MainScaffold` when the
current playback is *for this same lecture* (it already has full controls).
For a class that is not loaded, its seek and skip controls edit the saved
position through `PlaybackNotifier` (`seekSaved`/`skipSaved`), never the
player.

`NavigationTagPage`, `LecturePage`, and `SeriesPage` derive breadcrumbs
from the destination's `parentId` chain via `breadcrumbsProvider` — no
breadcrumb state is threaded through navigation.
`MetaTagPage` (`lib/src/pages/meta_tag_page.dart`) is structurally identical to
`NavigationTagPage` but uses `UserTarget.metaTag(metaTagId)` for its provider
call and `PageId.metaTag`. Both pages reuse `NavigationTagScreen` from `ui`.

`HomePage`, `FavoritesPage`, and `RecentsPage` call `navigateToTarget` from
`navigation_utils.dart` instead of a local `_navigateToTarget` method, fixing
the MetaTag URL bug (`/nav/meta:id` instead of the old `/nav/id`).

## Code generation

```sh
melos run build_runner
```

Generates `app_router.g.dart`.

## Do not

- Add pure widgets here. They belong in `ui`.
- Add providers, playback or persistence here. They belong in `app_core`.
- Import from `apps/demo`.
- Reach into another package's `src/` — always go through that package's
  library entry point.

## Keeping docs in sync

Whenever you add or rename a route or a tab, update this file and the sibling
`README.md`.
