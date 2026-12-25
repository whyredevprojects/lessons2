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

Downloads go through `background_downloader`; its updates become record
writes. Invariants that hold across the service:

- **`init()` gates every mutating call.** Calls that start, stop or remove
  downloads wait for it. It settles records left in progress by an earlier
  run against the downloader's own task records.
- **Every record write after an `await` re-reads the record first**: another
  call may have changed or removed it meanwhile.
- **Removal drops the record before awaiting anything** (one path for every
  kind of removal), so a later write can't bring it back.
- **Automatic downloads live only in app storage**, never a picked folder
  (see below).
- **A picked folder needs a persisted permission**, so it still works after
  a restart, and on iOS it must be re-activated before its files are
  touched. Only Android and iOS offer one. The location is read and changed
  only through the service and app_core's providers.
- **`localUri` returns a file only for a finished download**, and a record
  whose file has gone (removed outside the app, or one playback could not
  open) is forgotten so the class streams instead.
- **On iOS, downloads stay out of the iCloud backup**: they can be fetched
  again. The downloader marks each file as it saves it.
- **The media rule lives in `data_models`** (`mediaFor`); this package
  never picks a lecture's audio itself. The preferred audio version is given
  to the service when it is created and read at each download, so no caller
  can forget it.
- **Each record says which audio version its file is.** The user's download
  stays as saved whatever is preferred later; an automatic one in another
  version is replaced by the next `download` call.
- **File and task helpers live in their own files** (`download_files_io.dart`,
  `download_tasks_io.dart`); keep the service to bookkeeping.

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
- Everything else is a no-op or empty: web has no managed local file, so
  `localUri` is always null.

## Storage (`lib/src/storage/offline_hive.dart`)

Two boxes:

- `offline_downloads: Box<DownloadedLecture>` — records keyed by `lectureId`.
- `offline_settings: Box<String>` — the picked download folder (its URI and a
  name to show).

`initOfflineHive()` registers the generated adapters and opens both boxes. Top-
level `downloadsBox` / `offlineSettingsBox` getters expose them to the
repositories.

## Repositories

- `DownloadRepository` — the download records, read and watched by the
  service and app_core.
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
