# ui

Presentation layer for the `lecture_app` workspace. A collection of pure
Flutter widgets and screens that take data + callbacks in and emit events
out — no Riverpod, no routing, no network.

Screens are designed to be driven from `app_shell` (which wires them to
providers and routes) but are perfectly usable in isolation for tests and
widget previews.

## What's exported

Screens:

- `HomeScreen`
- `NavigationTagScreen`
- `LectureScreen` — `isFavorited` is `bool?`; `null` disables the button
- `SeriesScreen` — `isFavorited` is `bool?`; `null` disables the button
- `FavoritesScreen`
- `RecentsScreen`

Widgets:

- `AppScaffold` — responsive scaffold with optional breadcrumbs, bottom
  bar (mini-player slot), an optional back button, and nav rail / nav bar.
- `ContentErrorWidget`, `ContentLoadingIndicator`
- `AreaChooser`, `AreaSwitcher`, `AudioVersionNote`, `LectureTabsView`
- `DownloadButton`, `DownloadStatusGlyph`, `BulkDownloadBar`, `MiniPlayer`
- `SliverMoreGroup` — the collapsed "More (N)" group the lists put their
  extra items in; `ExtraContentNotice` — the strip on a page of extra
  content

Utilities:

- `ScreenSize`, `screenSizeOf(context)`, `horizontalPaddingFor(size)`,
  `gridColumnsFor(size)`, `ContentConstraint`

Test keys:

- `TestKeys` — stable `ValueKey` constants shared with integration tests.

Breakpoints: `< 600 px → compact`, `< 840 px → medium`, otherwise `expanded`.

## Usage

```dart
import 'package:ui/ui.dart';

HomeScreen(
  homeData: homeData,
  recentItems: recents,
  onTopLevelItemTapped: (item) => /* your routing */,
  onRecentItemTapped: (item) => /* your routing */,
);
```

## Widget Previews

Several widgets carry `@Preview` annotations (via `flutter/widget_previews`)
so they can be inspected in isolation.

## Dependencies

Flutter, `cached_network_image`, and `data_models`. Nothing else — this
package stays deliberately thin.
