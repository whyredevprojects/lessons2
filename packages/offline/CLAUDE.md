# CLAUDE.md — packages/offline

Lecture audio downloads — queueing, progress tracking, local playback paths,
and user-selectable save locations. Backed by Hive CE and the
[`background_downloader`](https://pub.dev/packages/background_downloader)
package on native platforms, with a separate web implementation selected via
conditional imports.

## Public API (`lib/offline.dart`)

- `DownloadedLecture` — Freezed model for the persisted record.
- `DownloadRepository` — CRUD + streams over the `offline_downloads` Hive box.
- `DownloadSettingsRepository` — the download folder the user picked on
  Android/iOS.
- `DownloadService` interface and `createDownloadService(...)` factory.
- `initOfflineHive()` — must be called at app startup to open the boxes.

## Platform split

```
download_service.dart                abstract class
download_service_factory.dart        picks an implementation via:
  import 'download_service_web.dart'
    if (dart.library.io) 'download_service_io.dart' as impl;
download_service_io.dart             Android / iOS / macOS / Linux / Windows
download_files_io.dart               IO: where record files are, reaching folders, deleting files
download_tasks_io.dart               IO: building download tasks (file names, priorities, ids)
download_service_web.dart            Flutter web
```

`download_service_factory.dart` is the **only** file app code should import.
The factory returns the right implementation at compile time.

### IO implementation (`IoDownloadService`)

- Uses `FileDownloader().updates` to listen for status and progress events.
- `download(Lecture)`:
  - Downloads `lecture.playableMedia` (the rule lives in `data_models`); a
    lecture without one is skipped.
  - On Android/iOS, if `DownloadSettingsRepository.getLocationUri()` is set,
    uses `UriDownloadTask` so the file lands in the user-chosen folder, where
    the user can see it in their files app. Such a record keeps the file's
    URI (`fileUri`, a `content://` URI on Android) and the folder
    (`folderUri`) instead of a path.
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
  repository writes. On `TaskStatus.complete`, clears the `taskId` and stores
  where the file is (a path, or for a picked folder the URI the update's task
  carries — `filePath()` throws for `content://`); on `failed` / `canceled` /
  `notFound`, deletes the record.
- `localUri(lectureId)` is what playback uses: the file's URI only when the
  download is **finished** and, for a `file` URI, the file is still there (a
  file removed outside the app drops its record, so the class streams). For
  a picked folder it first re-activates the folder (needed on iOS). A
  `content://` file can't be checked up front, so playback reports a file
  that fails to open through `forgetUnplayable`, which drops the record
  (deleting the file only if it is in app storage) so the class streams.
- Removal (`delete`, `cancel`, `removeAuto`, `forgetUnplayable`) goes
  through one path that drops the record before awaiting anything; `delete`
  also cancels a download in progress, `cancel` touches only those.
- Picking a folder goes through the service (`pickLocation`), which asks for
  a **persisted** permission so the folder still works after a restart. Only
  Android and iOS offer it (`supportsCustomLocation`). A folder stored by an
  older build, picked without that permission, is cleared at `init()`.
  The location is read and changed only through the service (`pickLocation`,
  `clearLocation`) and app_core's `downloadLocationProvider`.

### Automatic downloads (`isAuto` records)

A record is either the user's or automatic (`isAuto`). The rule for what a
`download` call does over an existing record lives in one pure function
(`download_request.dart`) shared with the test fake: the user's Download over
an automatic record **promotes** it (now theirs: shown, never removed
automatically; a queued task is re-queued as theirs, a running one carries
on), an automatic call over an automatic record marks it used, and nothing
touches the user's records. Automatic downloads always go to app storage
(never a picked folder), queue behind the user's, and may wait for Wi-Fi.
The flag is set on the first saved record, never after (that would race
task updates). Only `removeAuto` removes an automatic download on the
app's own initiative; it checks the record is still automatic and drops it
before awaiting, so a promotion can't be undone by a rotation in flight.
Hiding them from the UI is app_core's job, not this package's.

### Web implementation (`WebDownloadService`)

Web cannot use `background_downloader` (dart:isolate). Instead:

- `download(Lecture)` inserts a transient `<a href=... download=...>` into the
  document and clicks it — the browser takes over.
- `cancel`, `delete`, `init`, `localUri`, `pickLocation`, `clearLocation`,
  `fileSize` are all no-ops (web has no concept of a managed local file).

## Storage (`lib/src/storage/offline_hive.dart`)

Two boxes:

- `offline_downloads: Box<DownloadedLecture>` — records keyed by `lectureId`.
- `offline_settings: Box<String>` — the picked download folder (its URI and a
  name to show).

`initOfflineHive()` registers the generated adapters and opens both boxes. Top-
level `downloadsBox` / `offlineSettingsBox` getters expose them to the
repositories.

## Repositories

- `DownloadRepository`
  - `get(id)`, `getAll()`, `save(entry)`, `delete(id)`
  - `watch(id)` — emits current value + updates; `watchAll()` — same for the
    whole box.
- `DownloadSettingsRepository` — the picked download folder; cleared means
  app storage.

## Hive adapters

`lib/hive/hive_adapters.dart` generates adapters for `DownloadedLecture` with
`firstTypeId: 10`, leaving the 0–9 range to `app_services` to avoid collisions.
Run `melos run build_runner` after editing the spec or adding fields.

## Wiring (from `app_core/lib/src/providers/offline_providers.dart`)

- `downloadRepositoryProvider` / `downloadSettingsRepositoryProvider` — simple
  factory providers; `keepAlive`.
- `downloadServiceProvider` — calls `createDownloadService(...)` and
  `init()` eagerly; `keepAlive`.

`PlaybackNotifier.load` in `app_core` reads `downloadServiceProvider.localUri`
to prefer the on-device copy over the network URL when playing a lecture.

## Do not

- Call into `background_downloader` directly from UI or other packages. Go
  through `DownloadService`.
- Use `BaseDirectory` other than `applicationDocuments` without considering
  macOS sandboxing — the app documents directory is the sanctioned location.

## Keeping docs in sync

Whenever the `DownloadService` interface, the Hive schema, or the web/IO
split changes, update this file and the sibling `README.md`.
