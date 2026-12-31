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
`LibraryTab`'s name (so a tab's name never changes); a name no tab has
opens the library.

**What an app sets or adds** goes through one value, `LibraryConfig`
(`library_config.dart`, overridden by the app): the title, the home page's
header, About, the languages of its classes, the class page's plugins, something under the mini
player, buttons in every page's app bar, what can be done with a page's classes
(`ItemsAction`), and tabs of its own after the library's. With
`slimNavigation`, Favorites is a page opened from the menu instead of a tab,
Downloads is in the menu alone, and the menu's button stands beside Back, so
that neither is further away on any page. Its defaults add
nothing; keep it that way, so an app that sets none sees no change.

### The class page's slot (`lib/lecture_page_plugin.dart`)

A `LecturePagePlugin` gives tabs for a class (or none), shown under the
player, or beside it on a wide screen. It is how notes on a class get on its
page without the shell knowing what a note is; a plugin lives in a package of
its own that imports only this entry point.
- All playing goes through the plugin's `LecturePageScope`, never the player.
- A plugin can also put buttons under the player that jump to a page in one
  of the app's own tabs (the text a class learns). The class's page stays
  open in the library's tab.
- Tabs are built apart from the page's player, so the player's ticks don't
  rebuild them; a tab that follows the class listens to the scope's position.
- While the page's own player is scrolled out of view the shell's mini player
  stands in (`hidden_player.dart`); a tap on it scrolls back up. Every shell
  that mounts the library's pages follows this.

### What can be done with items (`src/items_action.dart`)

An `ItemsAction` (setting a goal, say) gets a button on every section's and
series' page and on a class's, and in the bar of the items picked from a page.
The shell does the buttons and the picking (`page_actions.dart`, over `ui`'s
`Picking`), and knows nothing of what an action does. With no actions nothing
can be picked. A section's page also has a heart, as a series and a class do.

### Sharing a class (`src/class_links.dart`)

An app whose classes have public pages sets `LibraryConfig.classLinks`: "Share"
is then on a class's page, and a tapped link to one opens here, by a
`ClassLinkHost` around the app.
- **The addresses are the website's own**, never one of ours in between: a
  shared link has to work without the app, for as long as the site does.
- **A tapped link plays nothing.** A time in it is offered above the player;
  the class's own Play goes on from where the listener stopped.
- **Links come from `openedLinksProvider`**, not as Flutter's routes. It is one
  stream for everyone who listens (`account` too): take only your own.
- A phone opens the links only when all three agree: the app's manifest, its
  `Runner.entitlements`, and the website's `.well-known` files. Before Android
  12, one host of the manifest that doesn't vouch for the app stops all of
  them, sign-in's included: the website goes live before the app does.
- A class that isn't in the app is offered on the website, in a page inside
  the app: handed to the device, its link would come back.

## Widgets

### `src/widgets/main_scaffold.dart` + `src/router/library_tab.dart`
`AppShellWrapper` is the scaffold the `StatefulShellRoute` builds around
every tab: bottom-nav routing, breadcrumbs, the Downloads action, the
long-press "Set start screen" dialog, and the mini player. It hides the
mini player itself, from the current route, when that route is the playing
class (which already has full controls). Pages never read
`playbackProvider` for this; they wrap their body in `PageScaffold`, which
carries the `PageId` key.

### `src/widgets/playback_mini_player.dart` + `src/widgets/start_screen_dialog.dart`
The player chrome every shell shares: `PlaybackMiniPlayer` binds `ui`'s
`MiniPlayer` to `playbackProvider` and opens the playing class's topics
sheet. `sleep_timer.dart` has the sleep timer's sheet and the two places that
open it and count it down: the mini player (its menu, and a row while one
runs) and the class page, beside the app's `ItemsAction`s. It has no switch
in Settings, where nobody would look for it. The start-screen confirmation
sits in its own small file. The mini player and it are
exported through `lecture_library.dart` for other shells.

**`libraryTabsProvider`** is the single source of truth for the tabs, the
shell's own and the app's (`LibraryConfig.tabs`): the router's branches, the
tab bar and the start screen all come from that one list of `LibraryTab`s.

**`PageId`** identifies each page (its test key).

## Router (`lib/src/router/app_router.dart`)

`appRouterProvider` returns a `GoRouter` whose library routes
(`lecture_library_route.dart`) are flat siblings under `/`; Favorites is a
tab of its own (`tab_routes.dart`, shared with other shells).
The route tree in code is the reference; build links with `LibraryPaths`.

**Downloads** (`/downloads`, `downloads_route.dart`) is a top-level route
beside the shell route, not in a branch, so it opens over the tabs full
screen and Back returns to the page it was opened from. Every shell mounts
it the same way, passing its home location: reached with no shell under it
(a link), its Close goes there. Its child route holds the
automatic-downloads settings, opened from a row at the top of the page;
automatic downloads themselves never appear on it (app_core hides them).

**Settings** (`/settings`, `settings_route.dart`) is the same kind of route,
opened from the menu: the interface's language first, in every app, then only
what the app offers. A shell with a text adds rows about reading it
(`reading_settings.dart`).

**The menu** (`app_menu.dart`, a drawer, in every app and shell) lists
Favorites (with `slimNavigation`), Downloads, Settings and About. Settings says "Language" in both languages, so
that whoever can't read the one in use finds the way out. Its button takes the app
bar's leading place wherever there is no Back.

**Two languages that are not each other's business.** The interface's
(app_core's `interfaceLanguageProvider`) is what the app's own words are in.
The classes' (`class_languages.dart`) is a filter, any one or several, for an
app that sets `LibraryConfig.classLanguages`: a button in the app bar and a
section of Settings. Neither sets the other. The shell only keeps the choice;
the app's content source leaves out what is hidden, from its lists alone:
what is opened by itself (a favorite, a link) opens whatever is hidden.

**Every shell's router is built with `shellRouter`** (`shell_router.dart`).
Routes are plain `GoRoute(builder:)`: go_router recognises material_ui's
`MaterialApp` and builds Material pages (transitions, predictive back)
itself, so the apps must use material_ui's `MaterialApp`. `shellRouter`
adds an error page whose Home goes to the shell's own home, and
go_router's URL-follows-push option. The router providers are kept alive
and dispose their router.

**Every shell mounts app_core's `PlaybackSessionHost` around its scaffold**
(it restores the last class and keeps automatic downloads alive).

Breadcrumbs are derived from the destination's `parentId` chain by
`breadcrumbsProvider`, so URLs are simple and stateless.

### Navigation contract (`navigation_utils.dart`, `library_paths.dart`)

- **Build every library link with `LibraryPaths`**: ids are file names and
  must be encoded; never interpolate an id into a path.
- **Within a tab, push; across tabs, go.** The library's routes are flat
  siblings under `/`, so `go` rebuilds the tab as `[/, target]`. Drilling
  down (and anything else opened from a page of the same tab) pushes, so
  Back goes up one level. A breadcrumb goes back to its page when the tab
  already has it (`openCrumb`), and jumps otherwise. Links from another tab
  or from the shell (favorites, progress, the mini player outside the
  library's tab) are jumps and use `go`; they leave the library's tab at
  `[/, target]`, so Back from there goes to the library's home. The one
  exception is a tab with `opensLibraryPages` (the search): go_router puts a
  page pushed from another branch in the tab it was pushed from, and there
  that is what is wanted, so that Back returns to the results.
- **Back.** The app bar's back button (`tabBack`) shows while the current
  tab can go back. `TabBackScope` sends system Back at another tab's root
  to the start tab (the saved start screen); at the start tab's root the
  app exits.
- **On the web, the app's Back follows the browser's history**
  (`web_history.dart`): the back button and breadcrumbs go back through
  the history when it holds exactly the pages being left, so the browser's
  Back and Forward stay in step; otherwise they pop. Shells get this from
  `shellRouter`.
- **Pages that navigate on their own** (LecturePage following autoplay)
  act only while they are the router's top page (`isTopPage`) and replace
  themselves rather than rebuilding the stack.

### `src/widgets/download_actions.dart`
The download bindings every shell shares: the Downloads app-bar action
(on every page, both shells), the per-class download button, the bar that
downloads a group of classes (confirming and capping through app_core's
bulk helpers), and the remove confirmation. Sections offer their direct
classes only, and say so when they also have sub-sections, series or
classes under "More".

## Pages (`lib/src/pages/`)

One page per route. Each page is a `ConsumerWidget` that:

- Reads the providers it needs.
- Adapts the data into props for the corresponding screen in `ui`.
- Converts screen callbacks into Riverpod mutations and `GoRouter` navigation
  (`context.go` / `context.push`).
- Wraps its body in `PageScaffold`; the shell's `AppShellWrapper` owns the
  mini player and bottom-nav routing.

For a class that is not loaded, its seek and skip controls edit the saved
position through app_core's `savedPositionsProvider`, never the player.

`NavigationTagPage`, `LecturePage`, and `SeriesPage` derive breadcrumbs
from the destination's `parentId` chain via `breadcrumbsProvider` — no
breadcrumb state is threaded through navigation.
`MetaTagPage` (`lib/src/pages/meta_tag_page.dart`) is structurally identical to
`NavigationTagPage` but uses `UserTarget.metaTag(metaTagId)` for its provider
call and `PageId.metaTag`. Both pages reuse `NavigationTagScreen` from `ui`.

Pages navigate only through `navigation_utils.dart` and `LibraryPaths`
(see the navigation contract above).

### Extra items ("More")

The screens put the items marked `extra` behind a "More" group; the pages
decide the rest from app_core's extra providers. A page of extra content
(`isEffectivelyExtraProvider`) shows `ExtraContentNotice`. A list opens its
group only when the loaded class is under one of its extra items
(`playingInsideExtraOfProvider`); deep links open nothing. `MetaTagPage`
tells the screen which children are effectively extra, since a meta tag
cuts across the tree. "Download all" on tag and series pages takes the
non-extra classes only and says so; on a page of extra content it takes
everything. Favorites, Recents and Progress show extras like any item.

## Code generation

```sh
melos run build_runner
```

Generates `app_router.g.dart`.

## Tests

`test/navigation_test.dart` (Back, the back button, jumps, Downloads),
`test/extra_items_test.dart` (the "More" group, notices and download bars
on the pages) and `test/library_paths_test.dart` (ids that need encoding)
run the real router over `data_mock`'s catalog or small fakes.

## Do not

- Add pure widgets here. They belong in `ui`.
- Add providers, playback or persistence here. They belong in `app_core`.
- Import from `apps/demo`.
- Reach into another package's `src/` — always go through that package's
  library entry point.

## Keeping docs in sync

Whenever you add or rename a route or a tab, update this file and the sibling
`README.md`.
