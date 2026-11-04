# app_shell

The lecture-library shell of the `lecture_app` workspace: the `GoRouter`
configuration, the page widgets (one per route) and the scaffold, built on
the providers and playback pipeline in `app_core` (re-exported, so apps need
only `package:app_shell/app_shell.dart`).

Consumers — typically `apps/demo` — install this package, override the two
infrastructure providers with their chosen data sources, and hand the router
to `MaterialApp.router`.

## What you get

- `appRouterProvider` — preconfigured `GoRouter` with routes for home,
  favorites, recents, navigation tags, lectures, series, and download
  settings.
- A full set of generated Riverpod providers for content, home, navigation,
  favorites, recents, downloads, and audio playback.
- `PlaybackState` + `PlaybackNotifier` — audio playback orchestrated with
  `just_audio` and `just_audio_background` via `AudioPlayerPort` /
  `AudioSessionPort` abstractions (swappable for tests). Prefers a locally
  downloaded file when one exists (via `offline`'s `DownloadService.localUri`).
  State includes an `isLoading` flag (true while the source is being fetched
  or buffered) and a nullable `error` message set when playback fails.
  Persists per-lecture resume position to Hive (throttled every 5 s while
  playing, and on pause / stop / dispose). On reload, seeks to the saved
  position without auto-playing — the user must tap play to resume.
- `PlaybackErrorListener` — drop-in `ConsumerWidget` that listens to the
  playback provider and shows a `SnackBar` whenever a new `error` appears.
  Wrap it around the router (via `MaterialApp.router`'s `builder`) so
  failures are surfaced from any page.
- `playbackPositionProvider(lectureId)` — stream of the saved
  `PlaybackPositionItem?` for a lecture, for UI surfaces that want to show
  a resume offset.
- `AppShellWrapper` — the scaffold around every tab: bottom-nav routing,
  breadcrumbs and the mini player, which it hides when the current route is
  the playing class. Pages wrap their body in `PageScaffold`.
- `PlaybackMiniPlayer` — the mini player (with the topics sheet) bound to
  playback, shared with other shells through `lecture_library.dart`.
- Page widgets that drive the screens in `ui`.

## Usage

Override the two infrastructure providers and pass
`appRouterProvider`'s result to `MaterialApp.router`:

```dart
import 'package:app_services/app_services.dart';
import 'package:app_shell/app_shell.dart';
import 'package:data_mock/data_mock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userState = await LocalUserStateDataSource.init();
await initOfflineHive();

runApp(
  ProviderScope(
    overrides: [
      contentDataSourceProvider.overrideWithValue(MockContentDataSource()),
      userStateDataSourceProvider.overrideWithValue(userState),
    ],
    child: Consumer(
      builder: (context, ref, _) => MaterialApp.router(
        routerConfig: ref.watch(appRouterProvider),
      ),
    ),
  ),
);
```

See `apps/demo/lib/main.dart` for the full working example.

## Routes

| Path | Page |
|------|------|
| `/` | Home |
| `/favorites` | Favorites |
| `/recents` | Recents |
| `/downloads` | Downloads (over the tabs; `/settings/downloads` redirects here) |
| `/downloads/automatic` | Automatic downloads settings |
| `/lecture/:lectureId` | Lecture (non-web only) |
| `/series/:seriesId` | Series |
| `/nav/:rest(.*)` | Navigation tag / lecture / series with breadcrumbs |

The `/nav/...` route encodes breadcrumb trails as path segments:
`/nav/torah/genesis/lecture/lec1` opens `lec1` with breadcrumbs
`[torah, genesis]`.

## Code generation

```sh
melos run build_runner
```

Regenerates provider files and the `PlaybackState` Freezed union.

## Dependencies

Workspace: `data_models`, `app_services`, `ui`, `app_core` (downloads reach
`offline` only through it). External:
`flutter_riverpod`, `riverpod_annotation`, `freezed_annotation`, `go_router`,
`just_audio`, `just_audio_background`, `audio_session`, `url_launcher`.
