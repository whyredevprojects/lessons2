# offline

Lecture download management for the `lecture_app` workspace. Handles
queueing, progress tracking, and locating the on-disk audio file for
playback.

## What it does

- On native platforms (Android / iOS / macOS / Linux / Windows), delegates
  to [`background_downloader`](https://pub.dev/packages/background_downloader)
  to run downloads in a background isolate with OS-level notifications.
- On web, falls back to a browser-level anchor-click download — no local
  file is retained, `localUri(...)` returns `null`.
- Persists download records in a Hive `Box<DownloadedLecture>` and stores the
  folder the user picked to save downloads in (Android Storage Access
  Framework / iOS document picker, with a permission kept across restarts)
  in a small settings box. Files saved there show in the device's files app.

The right implementation is chosen at compile time via `dart.library.io`
conditional imports in `download_service_factory.dart`.

## Getting started

Before using the repositories or service, open the Hive boxes once at startup:

```dart
import 'package:offline/offline.dart';

await initOfflineHive();
```

Then construct the service via the factory:

```dart
final service = createDownloadService(
  downloadRepository: DownloadRepository(),
  settingsRepository: DownloadSettingsRepository(),
  audioVersion: () => null, // the version preferred now; null: the original
);
await service.init();
```

In the workspace this is done via Riverpod — see
`packages/app_core/lib/src/providers/offline_providers.dart`.

## Usage

```dart
await service.download(lecture);         // enqueue (native) or browser-save (web)
await service.localUri(lecture.id);      // non-null only once finished (native)
await service.cancel(lecture.id);        // cancel a download in progress (a finished one is left alone)
await service.delete(lecture.id);        // remove a download: deletes its file, or cancels it if in progress
await service.fileSize(lecture.id);      // bytes of a finished app-storage download, or null
```

The download location (a folder the user picked, or app storage) is also set
through the service: `pickLocation()`, `clearLocation()`, and
`supportsCustomLocation` for whether picking is possible here.

Observe progress:

```dart
repository.watch(lecture.id).listen((rec) {
  // rec.progress is 0..1 while downloading, null when complete
});
```

## Hive type IDs

`DownloadedLecture` adapters start at `firstTypeId: 10` to avoid colliding
with `app_services` adapters (which use 0–9). When adding new persistent
types in this package, append new type IDs — do not renumber existing ones
without a migration.

## Code generation

```sh
melos run build_runner
```

## Dependencies

`data_models`, `hive_ce`, `hive_ce_flutter`, `background_downloader`,
`freezed_annotation`, `web`, and Flutter.
