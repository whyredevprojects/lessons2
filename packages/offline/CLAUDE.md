# CLAUDE.md — packages/offline

Lecture audio downloads — queueing, progress tracking, local playback paths,
and user-selectable save locations. Backed by Hive CE and the
[`background_downloader`](https://pub.dev/packages/background_downloader)
package on native platforms, with a separate web implementation selected via
conditional imports.

## Public API (`lib/offline.dart`)

- `DownloadedLecture` — Freezed model for the persisted record.
- `DownloadRepository` — CRUD + streams over the `offline_downloads` Hive box.
- `DownloadSettingsRepository` — single-setting KV for the download-location
  URI on Android/iOS.
- `DownloadService` interface and `createDownloadService(...)` factory.
- `initOfflineHive()` — must be called at app startup to open the boxes.

## Platform split

```
download_service.dart                abstract class
download_service_factory.dart        picks an implementation via:
  import 'download_service_web.dart'
    if (dart.library.io) 'download_service_io.dart' as impl;
download_service_io.dart             Android / iOS / macOS / Linux / Windows
download_service_web.dart            Flutter web
```

`download_service_factory.dart` is the **only** file app code should import.
The factory returns the right implementation at compile time.

### IO implementation (`IoDownloadService`)

- Uses `FileDownloader().updates` to listen for status and progress events.
- `download(Lecture)`:
  - Picks the first `audio` representation (falls back to `representations.first`).
  - On Android/iOS, if `DownloadSettingsRepository.getLocationUri()` is set,
    uses `UriDownloadTask` so the file lands in the user-chosen directory
    (SAF / PHPicker).
  - Otherwise uses `DownloadTask` under `BaseDirectory.applicationDocuments`
    + `directory: 'lectures'`.
  - Persists a `DownloadedLecture` with `taskId` + `progress: 0.0`.
- `init()` turns on the downloader's task tracking (`FileDownloader().start`)
  so tasks survive restarts, then settles records left in progress by an
  earlier run (kept while queued, finished or dropped from the task's
  recorded state). Calls that start or stop downloads wait for `init()`.
- Every record write after an `await` re-reads the record first: another
  call may have changed or removed it meanwhile.
- `_handleUpdate` translates `TaskProgressUpdate` and `TaskStatusUpdate` into
  repository writes. On `TaskStatus.complete`, clears the `taskId`, stores
  the final `filePath`; on `failed` / `canceled` / `notFound`, deletes the
  record.
- `localPath(lectureId)` returns the path only when the download is
  **finished** (`taskId == null && filePath.isNotEmpty`) and the file is
  still there; a file removed outside the app drops its record, so the
  class streams instead.
- `delete(lectureId)` deletes the underlying file (if any) and the record.
- `cancel(lectureId)` cancels the in-flight task and removes the record.

### Web implementation (`WebDownloadService`)

Web cannot use `background_downloader` (dart:isolate). Instead:

- `download(Lecture)` inserts a transient `<a href=... download=...>` into the
  document and clicks it — the browser takes over.
- `cancel`, `delete`, `init`, `localPath` are all no-ops (web has no concept
  of a managed local path).

## Storage (`lib/src/storage/offline_hive.dart`)

Two boxes:

- `offline_downloads: Box<DownloadedLecture>` — records keyed by `lectureId`.
- `offline_settings: Box<String>` — currently only holds `download_location_uri`.

`initOfflineHive()` registers the generated adapters and opens both boxes. Top-
level `downloadsBox` / `offlineSettingsBox` getters expose them to the
repositories.

## Repositories

- `DownloadRepository`
  - `get(id)`, `getAll()`, `save(entry)`, `delete(id)`
  - `watch(id)` — emits current value + updates; `watchAll()` — same for the
    whole box.
- `DownloadSettingsRepository`
  - `getLocationUri` / `setLocationUri` / `clearLocationUri`

## Hive adapters

`lib/hive/hive_adapters.dart` generates adapters for `DownloadedLecture` with
`firstTypeId: 10`, leaving the 0–9 range to `app_services` to avoid collisions.
Run `melos run build_runner` after editing the spec or adding fields.

## Wiring (from `app_core/lib/src/providers/offline_providers.dart`)

- `downloadRepositoryProvider` / `downloadSettingsRepositoryProvider` — simple
  factory providers; `keepAlive`.
- `downloadServiceProvider` — calls `createDownloadService(...)` and
  `init()` eagerly; `keepAlive`.
- `lectureDownloadProvider(lectureId)` / `allDownloadsProvider` — stream
  providers used by the UI.

`PlaybackNotifier.load` in `app_core` reads `downloadServiceProvider.localPath`
to prefer the on-disk copy over the network URL when playing a lecture.

## Do not

- Call into `background_downloader` directly from UI or other packages. Go
  through `DownloadService`.
- Use `BaseDirectory` other than `applicationDocuments` without considering
  macOS sandboxing — the app documents directory is the sanctioned location.

## Keeping docs in sync

Whenever the `DownloadService` interface, the Hive schema, or the web/IO
split changes, update this file and the sibling `README.md`.
