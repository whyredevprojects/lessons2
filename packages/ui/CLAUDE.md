# CLAUDE.md — packages/ui

Presentation-only Flutter widgets and screens. **No Riverpod, no GoRouter, no
network, no Hive.** Screens take data + callbacks as constructor arguments and
emit events back via those callbacks. This keeps them trivial to preview and
test, and lets `app_shell` drive them with whatever state-management story it
likes.

## Public API (`lib/ui.dart`)

### Screens (`lib/src/screens/`)

- `HomeScreen` — hero image + top-level items + recent items. The items are
  compact rows (small tiles on wider screens); they are cards only when one of
  them has an image.
  Callbacks: `onTopLevelItemTapped`, `onRecentItemTapped`, `onViewAllRecents`.
- `NavigationTagScreen` — list of `NavigationChild`s under a tag.
- `LectureScreen` — lecture detail view (play controls, resources, favorite).
  Accepts `isLoading` — when true the main play button shows a spinner and is
  disabled. **`isFavorited` is `bool?`** — `null` means loading/unknown and
  disables the favorite button (breaking change for external consumers).
  With `tabs` it lays them out under the player or beside it
  (`LectureTabsView`) and reports when play / pause scrolls out of view.
- `SeriesScreen` — list of lectures in a series. **`isFavorited` is `bool?`**
  — same semantics as `LectureScreen`.
- `FavoritesScreen` — list of favorited items.
- `RecentsScreen` — full list of recent items.
- `AutoDownloadSettingsScreen` — the automatic-downloads settings (switch,
  look-ahead, keep-up-to, Wi-Fi only, remove them); sliders report when a
  drag ends.

### Test keys (`lib/src/test_keys.dart`)

- `TestKeys` — stable `ValueKey` constants shared between widget tests and
  integration tests. Single source of truth so test IDs never drift from the
  widgets they target. Exported from `lib/ui.dart`.

### Widgets (`lib/src/widgets/`)

- `AppScaffold` — the reusable scaffold for pages. Has a responsive layout
  (bottom `NavigationBar` on compact, `NavigationRail` on medium/expanded),
  an optional breadcrumb bar under the AppBar, a slot for a bottom bar (used
  for the mini player), customisable AppBar actions, and a back button
  shown only when the caller passes `onBack` (the shell knows whether the
  current tab can go back; this widget does not). Ships with
  `@Preview`s so you can inspect it in widget-preview tooling.
- `ContentErrorWidget`, `ContentLoadingIndicator` — conventional loading /
  error states used across screens. `ContentErrorWidget` takes an optional
  `onRetry` plus a generic `actions: List<Widget>` so callers can append
  context-specific remediation buttons without the widget knowing about
  favorites/recents/etc.
- `DownloadButton` — a button that reflects download state (not started /
  in progress / complete) and emits tap events; a downloaded file is removed
  from a menu, never on one tap. `DownloadStatusGlyph` is its small,
  non-interactive mark for list rows.
- `BulkDownloadBar` — download a group of classes at once, with its
  progress; callers confirm and cap. `NavigationTagScreen` and
  `SeriesScreen` take a `header` slot for it, and class rows take a
  download status to mark.
- `MiniPlayer` — compact persistent playback bar (title, progress, play /
  pause, skip, speed, tap-to-open). Accepts `isLoading` — when true, the
  play/pause slot renders a `CircularProgressIndicator` in place of the
  icon button.
  When given the current topic and a show-topics callback it adds a "Now: …"
  line and a topics button (`TopicList` renders the list).
  The speed and the sleep timer are in its menu, whose button shows a speed
  other than 1×; Stop stays on the bar, as the more used (the owner's choice).
- `SliverMoreGroup` — the "More (N)" group at the end of a list, holding
  the items marked `extra` (kept available, not offered by default):
  closed per visit, opened by a tap or by the page (`initiallyExpanded`),
  never closed on its own. A sliver, so its state survives scrolling;
  screens that use it are `CustomScrollView`s. Callers omit it with no
  extras and pass `collapsible: false` when a list has only extras.
  `ExtraContentNotice` is the strip a page of extra content shows at its
  top. `HomeScreen`, `NavigationTagScreen` and `SeriesScreen` split their
  items into the main list and this group themselves (from the models'
  `extra` flag, or `NavigationTagScreen.isExtra`); `SeriesScreen` and
  `LectureScreen` take a `notice` slot. Which pages are extra content is
  app_shell's call, not this package's.
- `ListRow` — a row of a long list, set apart from the next by a line and
  tighter title lines, in an app whose theme has a `ListRowTheme` (the
  Archive's); elsewhere it changes nothing. Every page's list of `ListTile`s
  goes through it; home, settings, sheets and grids don't.
- `Picking` / `Pickable` — picking several items of a list, by a long press
  or a button, with a bar of what to do with them. Its picks end with the
  page, and Back ends them first.
- `AudioVersionNote` — the line about which version of the audio plays.
- `SpeedMenu`, `SeekSlider`, `LectureLengthWithDownloadMark` — player and
  class-row pieces shared by `MiniPlayer`, `LectureScreen` and the class lists.
  `SeekSlider` tells a scroll that starts on it from a seek; every progress
  bar goes through it, never a bare `Slider`.
  A row shows the class's own subtitle, if any, over its length. Classes are
  listed one to a line at any width, never in a grid.

### Utilities (`lib/src/utils/`)

- `ScreenSize`, `screenSizeOf(context)`, `horizontalPaddingFor(size)`,
  `gridColumnsFor(size)`, `ContentConstraint` — breakpoint helpers. Breakpoints
  are `< 600 → compact`, `< 840 → medium`, otherwise `expanded`.
  `ContentConstraint` caps content at 960px wide on expanded screens.
- `formatLength` — the one format for a class's audio length (not byte
  sizes), exported for the shells; see `duration_utils.dart`.

## Dependencies

Flutter, `data_models`, and `cached_network_image`. Do **not** add
`flutter_riverpod`, `go_router`, `hive`, HTTP clients, or references to
`app_shell` / `app_services` / `offline` here — those belong one layer up.

## Widget Previews

Several widgets (e.g. `AppScaffold`, `MiniPlayer`) carry `@Preview`
annotations for Flutter's `widget_previews` tool. When adding new widgets,
consider adding a preview — they document the component without needing the
full app.

## Responsive behaviour

Screens use `ContentConstraint` to center+cap content on wide displays and
`gridColumnsFor(size)` to switch between 1 / 2 / 3 column layouts. If you
tweak breakpoints, change them in `responsive_utils.dart` — not per-screen —
so they stay consistent.

## Do not

- Reach for Riverpod `ref`. If a screen needs derived data, accept it as a
  constructor argument and let `app_shell` compute it.
- Navigate directly. Emit a callback; `app_shell` wires it to `context.go(...)`.
- Read from Hive / network.

## Keeping docs in sync

Update this file and the sibling `README.md` when adding or removing exported
widgets/screens, changing their callback signatures, or altering the
breakpoint logic.

## Two languages, two directions

Words come from `context.l10n` ([`packages/l10n`](../l10n/CLAUDE.md)), never
from a literal here. The screens run right to left in Hebrew, so insets and
alignments are the directional kind; the transport buttons, the seek bar and
its times stay left to right, as players everywhere do.
