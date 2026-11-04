# Plan: automatic downloads (auto-download + rotation), re-verified against master @ f128854

Companion to `auto-download-brief.md` (same folder). The brief's **product decisions (sections 1 and 8) are final**
and are not repeated here. This plan replaces brief sections 2, 3, 4.4, 4.5, 4.8 and 7 where they changed, and
says which of the brief's design details still hold.

Legend: **[V]** = verified (I read the code / package source at that line); **[U]** = unverified (inferred, check while implementing).
All repo paths are relative to `/home/user/lessons2`. `bd/…` refers to `background_downloader` 9.5.4 source
(the version pinned in `pubspec.lock:92-99` [V]), extracted from the pub.dev archive.

> **Implemented** on this branch. Changes from the plan below: the
> custom-folder fix (§3.3) was done properly, which added `fileUri` / `folderUri`
> to `DownloadedLecture` at Hive indices 6–7, so `isAuto` / `lastUsedAt` are at
> **8–9**; `localPath` became the async `localUri`; the sync records read is
> `currentRecords()`; `downloadIndex` derives from the raw records directly (not
> through `visibleDownloads`, see the commit for why); eviction may also cancel
> automatic downloads still **waiting to start** (after finished ones), since
> Wi-Fi-only ones on cellular otherwise grow past "keep up to"; "Remove
> automatic downloads" goes through the controller, and only a download that
> vanished while in progress is skipped for the rest of the session.
>
> **Reviewed.** An independent review is in `auto-download-plan-review.md`. Section **R** (right below) records the
> corrections adopted from it. **Where R conflicts with a later section, R wins.**

## R. Review amendments (adopted)

- **R1 (F1, blocker): controller lifetime and record reads.**
  - A keepAlive provider started with a single `ref.read` has no listeners in Riverpod 3, so it goes inactive. Its
    subscriptions are then deactivated, and the Hive `watchAll()` stream pauses.
  - Therefore: each scaffold (`AppShellWrapper`, `TextShellScaffold`) keeps a **lasting
    `ref.listen(autoDownloadControllerProvider, (_, __) {})` in `build`**, as the brief said. Not a one-off `ref.read`.
  - At plan and eviction time, the controller reads records **synchronously** through a new `DownloadService`
    method (for example `List<DownloadedLecture> records()`). IO returns `downloadRepository.getAll()`, the fake its
    `records`, and `_NoopDownloadService` gets the method too. Don't use `service.downloadRepository`, because the fake's
    getter throws.
  - `autoDownloadRecordsProvider` stays only for the settings counter.
- **R2 (F2): atomic auto-only removal.**
  - Add `Future<void> removeAuto(String id)` to `DownloadService`. It does a sync `get` and returns if the record is
    null or manual. Otherwise it removes the record **before any await**, then cancels the task if one is running, or
    deletes the file if the download had finished.
  - Eviction, turning the feature off, and "Remove automatic downloads" all go through `removeAuto` only. None of them
    use `delete`, `cancel` or `removeDownloads`.
  - This makes "promotion beats eviction" hold, and a cancelled-but-already-finished download never leaves an orphaned
    file.
- **R3 (F3): §3.2 fix details.**
  - `IoDownloadService` gets a `_ready` completer that `download`, `cancel` and `removeAuto` await.
  - `init()` snapshots in-progress records before its first await, then calls
    `await FileDownloader().start(doRescheduleKilledTasks: false)`, which tracks tasks and resumes from background.
    Only after that does it prune, keeping any record found in `database.recordForId` **or** `allTasks()`.
  - Delete the tracking-DB record in `_handleUpdate` when a task completes, fails or is cancelled, so the database
    stays small.
- **R4 (F4): protection and cancellation.**
  - Every eviction run protects `{currentLecture?.id} ∪ last window`. This includes the runs at startup and when
    "Keep up to" is lowered.
  - A running plan re-checks `enabled`, against a generation counter that increments on each toggle, before each
    enqueue and each eviction.
  - Settings changes reach the controller through `ref.listen(appSettingsProvider.select(...))` in `build`, never
    `ref.watch`.
- **R5 (F5): promoting an in-progress auto task.**
  - A *queued* auto task is always cancelled and re-enqueued as manual, so it gets manual priority and no Wi-Fi gate.
  - A task already *running* just flips `isAuto`.
  - The re-enqueued task is a plain `DownloadTask` in app storage, never SAF. This is safe only together with 3.1's
    "ignore updates whose taskId ≠ record.taskId" guard.
- **R6 (F6): tests to add.**
  - (a) A controller started by a single `container.read` still sees records added later.
  - (b) A promotion between snapshot and eviction is not deleted.
  - (c) `removeAuto` on a finished record deletes it, not cancels it.
  - (d) Startup eviction never removes `currentLecture`.
  - (e) Turning the feature off mid-plan enqueues nothing more.
  - (f) Existing text_shell widget tests pass with the controller mounted. Their fake `playbackProvider` overrides
    must only be listened to, never called, while the feature is disabled.
- **Nits, decided:**
  - **F7:** the entry row shows only `Off` or `On · N ahead · keeps up to M · Wi-Fi only`. The auto count appears only
    on the sub-page's Remove button, per brief 4.5.
  - **F8:** keep the `ui` screen plus `app_shell` binding page split from §4 (it follows app_shell's CLAUDE.md rule).
  - **F9:** no child redirect, because the parent `/downloads` web redirect already covers `/downloads/automatic`.
  - **F10:** setters build from the data source's current sync value, not from `state`. Sliders write on `onChangeEnd`.
  - **F11:** turning Wi-Fi-only *off* cancels and re-enqueues queued auto tasks without the Wi-Fi gate. Turning it
    *on* affects only future tasks.
  - **F12:** `visibleDownloadsProvider` skips emitting when the filtered list is unchanged.
  - **F13:** the `offline` Hive tests use `Hive.init(tempDir)` plus `registerAdapters()`; add `test` to dev
    dependencies if it's missing.

---

## 0. What changed since the brief (commit 04dd251, merged as f128854)

"Make downloads reachable from everywhere, including the text" [V, `git show 04dd251`]:

- `app_shell/lib/src/pages/download_settings_page.dart` **deleted**. Replaced by
  `app_shell/lib/src/pages/downloads_page.dart`, a **top-level** route `/downloads`
  (`app_shell/lib/src/router/downloads_route.dart`), mounted beside the shell route in both shells
  (`app_shell/lib/src/router/app_router.dart:21`, `text_shell/lib/src/router/text_router.dart:29`) [V].
  `/settings/downloads` redirects to it (`app_shell/lib/src/router/lecture_library_route.dart:24-27`) [V].
  On web the route redirects to `/` (`downloads_route.dart`, `redirect: kIsWeb ? '/' : null`) [V].
- A Downloads app-bar action (`DownloadsAction`, `app_shell/lib/src/widgets/download_actions.dart:14-31`) on every page of both
  shells, with a badge from `activeDownloadCountProvider` [V].
- One **index provider**: `downloadIndexProvider` (`app_core/lib/src/providers/offline_providers.dart:45-50`) and
  `activeDownloadCountProvider` (`:53-58`), plus `downloadsSupportedProvider` (`:12-13`, `!kIsWeb`) [V].
- Bulk helpers `app_core/lib/src/downloads/bulk_download.dart` (summary, queue, cancel, remove; caps) [V].
- `FakeDownloadService` + `FakeDownloadSettingsRepository` in `app_core/lib/src/testing/fake_download_service.dart`,
  exported via `app_core_testing.dart` [V].
- Download marks on class rows (`app_shell/lib/src/widgets/lecture_tile.dart:29-32`), bulk bars on section and series
  pages, the text shell's class sheet with per-class buttons and a chapter bar [V].
- `IoDownloadService` / `DownloadService` / `DownloadedLecture` were **not touched** by that commit [V: `git diff 95e93d7 f128854 --stat -- packages/offline` is empty].

---

## 1. Brief references re-verified

| Brief reference | Status now | Evidence / replacement |
|---|---|---|
| `DownloadService` manual `download/cancel/delete/localPath` (`offline/lib/src/service/download_service.dart`) | **Holds** | `download_service.dart:5-14` [V] |
| IO impl uses `background_downloader`; web impl is `<a download>` | **Holds** | `download_service_io.dart`, `download_service_web.dart:36-49` [V] |
| `DownloadedLecture`, box `offline_downloads`, keyed by `lectureId`, typeId 10, no auto marker | **Holds** | `downloaded_lecture.dart:5-14`; `offline_hive.dart` (`_downloadsBoxName`); `hive_adapters.g.yaml`: typeId 10, **nextIndex 6** [V] |
| `AppSettings` holds only `startDestination`, `autoplayNext` | **Holds** | `data_models/lib/src/app_settings.dart:7-10`; `app_services/lib/hive/hive_adapters.g.yaml` AppSettings typeId 6, **nextIndex 2** [V] |
| `AppSettingsNotifier` reactive | **Holds** | `app_core/lib/src/providers/app_settings_provider.dart:10-36` [V] |
| `nextLectureResolverProvider` / `NextLectureFinder`; text shell overrides it | **Holds** | `app_core/lib/src/playback/next_lecture_resolver.dart`; `text_shell/lib/text_shell.dart:41`; `TextNextLectureResolver` `text_shell/lib/src/providers/text_playback.dart:400-430` (next class of same teacher on the followed chapter, then null) [V] |
| `PlaybackNotifier` series id is private `_currentSeriesId` | **Holds** | `playback_providers.dart:64` (field), `:212` (set in `load`), `:301` (used by autoplay), `:361` (cleared in `stop`) [V]. `PlaybackState` has no `seriesId` (`playback_state.dart:8-17`) [V] |
| UI consumer `lectureDownloadProvider` in `lecture_page.dart` | **Gone** | `lecture_page.dart:68-71` now builds `LectureDownloadButton`, which reads `downloadIndexProvider.select(...)` (`download_actions.dart:61-63`). `lectureDownloadProvider` (`offline_providers.dart:33-35`) has **no remaining consumers** in `packages/` or `apps/` [V, grep] |
| UI consumer `allDownloadsProvider` in `download_settings_page.dart` | **Moved** | `downloads_page.dart:28` watches `allDownloadsProvider` **directly** (not the index) [V]. Tests override `allDownloadsProvider` with `FakeDownloadService.watchAll()` (`text_shell/test/downloads_entry_test.dart:68`, `text_shell/test/reader_page_test.dart:179`) [V] |
| "Only settings-like page is `download_settings_page.dart` reached from the Downloads action" | **Changed** | It's `DownloadsPage` now: a list page (in-progress, downloaded, location). No other settings page exists in either shell (see §3) [V] |
| `app_core/lib/src/offline/auto_download_policy.dart` | **Rename** | `app_core/lib/src/offline/` doesn't exist; download code lives in `app_core/lib/src/downloads/` [V]. Use `app_core/lib/src/downloads/auto_download_*.dart` |
| `autoDownloadSupportedProvider` (`!kIsWeb`) | **Superseded** | Reuse `downloadsSupportedProvider` (`offline_providers.dart:12-13`) — same meaning, already the gate every download surface uses [V] |
| Start controller next to `restoreLast()` in `AppShellWrapper` / `TextShellScaffold` | **Holds, details differ** | Both call `restoreLast()` in an `initState` post-frame callback, not in `build`: `app_shell/lib/src/widgets/main_scaffold.dart:31-35`, `text_shell/lib/src/widgets/text_shell_scaffold.dart:40-52` [V] |
| `implements DownloadService` fakes in `playback_completion_test.dart` and `just_audio_port_test.dart` | **Holds, plus one** | `_NoopDownloadService` `app_core/test/playback_completion_test.dart:323` (explicit `download(Lecture)` override → must change signature); `_NoDownloads` `app_core/test/just_audio_port_test.dart:325` (uses `noSuchMethod`, only overrides `localPath` → **no change needed**); **new**: `FakeDownloadService` `app_core/lib/src/testing/fake_download_service.dart:13` [V] |
| `FakeAudioPlayerPort.emitPlaying/emitPosition` | **Holds** | `app_core/lib/src/testing/fake_audio_player_port.dart:48,53` [V] |
| `userStateDataSource.getCompletions()` one-shot | **Holds** | `app_services/lib/src/user_state_data_source.dart:33` [V] |
| Single-watcher rule for completions | **Holds** | `app_core/CLAUDE.md` "progress_providers.dart" section [V] |
| `legacy_playback_position_test.dart` as model for a legacy-record test | **Holds** | `app_services/test/legacy_playback_position_test.dart` [V]. `offline` has **no `test/` dir** yet [V] |
| Generated adapters default `@Default` fields when missing | **Holds** | e.g. `app_services/lib/hive/hive_adapters.g.dart:183-184` (`fields[1] == null ? true : …`) [V]. So old records read as defaults. |

---

## 2. Every UI surface that shows download state, and how auto records are handled

**Rule chosen:** filter once in app_core. Add `visibleDownloadsProvider` (manual records only, keeps the
`AsyncValue` loading/error shape) derived from the raw `allDownloadsProvider`; make `downloadIndexProvider`
derive from it. Everything the UI reads then excludes auto records without any widget changing.

Data flow after the change:

```
allDownloadsProvider (RAW: every record incl. auto; tests override this)
  ├── visibleDownloadsProvider      (isAuto == false)   ← DownloadsPage
  │     └── downloadIndexProvider    (by id)             ← every other UI surface + bulk helpers' callers
  │           └── activeDownloadCountProvider            ← app-bar badge
  └── autoDownloadRecordsProvider   (isAuto == true)    ← auto-download controller + settings count/remove
lectureDownloadProvider(id)          (maps auto → null; currently unused, see note)
```

| Surface | Reads today | Auto record handling | Change needed |
|---|---|---|---|
| Lecture page button | `LectureDownloadButton` → index (`download_actions.dart:61-66`) [V] | Shows **Download**. Tap → `service.download(l)` (manual) → promotion → record becomes manual → index emits it → "Downloaded" | none (index filtered) |
| Downloads page — "Downloading (n)" list + **Cancel all** | `allDownloadsProvider` direct, `active` from it (`downloads_page.dart:28, 110, 115-127`) [V] | Auto in-progress tasks **not listed, not counted, not cancelled** by Cancel all | switch `:28` to `visibleDownloadsProvider` |
| Downloads page — "Downloaded" list, "n classes" count, per-row remove, **Delete all** | same list (`:111-113, 145-186`) [V] | Auto files **not listed/counted; Delete all leaves them** (they have their own "Remove automatic downloads") | same one-line switch |
| App-bar badge count | `activeDownloadCountProvider` ← index (`offline_providers.dart:53-58`; `download_actions.dart:20`) [V] | **Excludes** auto tasks (a badge counting invisible work would be inexplicable) | none |
| Class rows (lecture tile marks) | index `.select` (`lecture_tile.dart:29-32`) [V] | No mark | none |
| Series page rows | `downloadIndex` + `downloadMarkOf` (`series_page.dart:28-30, 78-79`) [V] | No mark | none |
| Section / series / chapter bulk bars (`GroupDownloadBar`) and their "already downloaded" logic | `summarizeDownloads(items, index)` (`download_actions.dart:113-115`; `bulk_download.dart:74-100`) [V] | Auto ids count as **not downloaded** → they're in `toDownload` → bulk download **promotes** them (via `queueDownloads` → `service.download(l)`, `bulk_download.dart:110-128`). Consistent with "tapping Download promotes". Cap/confirm counts include them (fine: from the user's view they aren't downloaded) | none |
| Bulk bar **Cancel** / **Remove all** | `cancelDownloads` / `removeDownloads` with `ref.read(downloadIndexProvider)` (`download_actions.dart:135-141`; `bulk_download.dart:131-157`) [V] | Only act on ids present in the index → **never touch auto records** | none |
| `startBulkDownload` skip logic | `summarizeDownloads(... ref.read(downloadIndexProvider))` (`download_actions.dart:158`) [V] | Same as bars: auto = to download = promote | none |
| Text shell class sheet rows | `LectureDownloadButton(lectureId:, title:)` (`chapter_reader_page.dart:640-641`) [V] | As lecture page | none |
| Text shell chapter bar | `GroupDownloadBar` (`chapter_reader_page.dart:626-638`) [V] | As bulk bars | none |
| Text shell toolbar "selected class downloaded" | index `.select(isFinished)` (`chapter_reader_page.dart:433-437, 467`) [V] | Shows not downloaded | none |
| `lectureDownloadProvider(id)` | no consumers [V] | Map auto → `null` so it can't leak if reused | small change (deleting it would also be fine; I recommend filtering to avoid API churn) |

**What the controller reads instead:** `autoDownloadRecordsProvider` (new, derived from raw `allDownloadsProvider`; empty
when `!downloadsSupported`). The controller keeps it alive with `ref.listen` **only while enabled** and uses the
latest value for eviction. Reading `allDownloadsProvider` (not `downloadRepositoryProvider.getAll()`) means tests feed it
the same way they already do (`allDownloadsProvider.overrideWith((ref) => fake.watchAll())`), no Hive needed.
The settings page uses the same provider for "Remove automatic downloads (n)".

**Guard rails:** doc-comment `allDownloadsProvider` as "raw, includes automatic downloads — UI reads
`visibleDownloadsProvider` / `downloadIndexProvider`", and say so (direction only) in app_core's CLAUDE.md.
I recommend **not** renaming `allDownloadsProvider` (would touch both text_shell test files and the fake's doc for little gain).

---

## 3. Pre-existing issues in `offline/lib/src/service/download_service_io.dart` (brief §3)

All four are **still present**: the file is unchanged since 95e93d7 [V].

### 3.1 Lost-update race in `_handleUpdate` — **still present** [V]
`download_service_io.dart:148-178`: `existing()` snapshot at `:161`, `await update.task.filePath()` at `:165`, then
`save(e.copyWith(filePath:, taskId: null, progress: null))` at `:166-168`. A promotion (`isAuto:false`) or `lastUsedAt`
touch made during the await is overwritten. **Hard prerequisite.** Fix: after the await, re-read
`downloadRepository.get(e.lectureId)`, bail if null or `taskId != update.task.taskId`, then `copyWith` on the fresh record.
The progress branch (`:157-159`) has no await between read and write, so it's fine [V].
Also wrap the `complete` branch in try/catch: an exception from `filePath()` (see 3.3) is currently an unhandled async error
and leaves the record "in progress" forever.

### 3.2 `init()` pruning vs `trackTasks()` — **confirmed bug** [V]
- `init()` (`download_service_io.dart:59-72`) deletes every in-progress record for which
  `FileDownloader().database.recordForId(taskId)` is null (`:69-70`).
- In 9.5.4 the database is only written for tracked groups: `_consumeUpdateTaskInDatabase` starts with
  `if (trackedGroups.contains(null) || trackedGroups.contains(task.group))` (`bd/lib/src/base_downloader.dart:1091`);
  `trackedGroups` is only filled by `trackTasks` (`:586-588`). Docs: "Database where tracked tasks are stored. Activate tracking
  by calling [trackTasks]" (`bd/lib/src/file_downloader.dart:32-36`); `TaskRecord` "as recorded in persistent storage if
  [FileDownloader.trackTasks] has been called" (`bd/lib/src/database.dart:234`).
- The repo never calls `trackTasks`, `trackTasksInGroup`, `start` or `resumeFromBackground` [V, grep over `packages/` and `apps/`].
- **Effect:** on every app start, every in-progress record is deleted. Downloads still running natively (or finished while the
  app was suspended/killed) complete into `applicationDocuments/lectures/<id>.mp3` with no record → orphaned files nobody can
  see or delete. Also, without `resumeFromBackground()` (`file_downloader.dart:640` → `base_downloader.dart:211-233`,
  the only caller of `retrieveLocallyStoredData`) undelivered status updates stored while the app was in the background are
  never replayed [V].
- **Why it matters here:** auto-downloads are queued silently (Wi-Fi-only ones may wait hours). With this bug they are
  pruned at the next launch and their files later orphaned outside rotation → unbounded storage. Treat as a **hard
  prerequisite** too.
- **Fix (recommended):** in `init()`, after subscribing to the relay (already first, `:60-62`):
  `await FileDownloader().trackTasks();` (default `markDownloadedComplete: true` emits `complete` for tasks whose file exists,
  `base_downloader.dart:586-610`, which our listener turns into finished records), then
  `await FileDownloader().resumeFromBackground();`. Then prune only records whose task is in neither
  `database.recordForId(taskId)` nor `FileDownloader().allTasks()` (`file_downloader.dart:477`, native queue) — the second check
  covers tasks enqueued by builds that never tracked. Optional: `rescheduleKilledTasks()` after a delay
  (`file_downloader.dart:644-668`). Note: `markDownloadedComplete` skips `UriDownloadTask` on Android (`base_downloader.dart`
  comment above `:586`) [V].
- One-time legacy orphans (files under `lectures/` with no record) can't be recovered by the above; optional cleanup: on init,
  delete `lectures/*.mp3` that no record references. [U: decide with downloads owner; low priority.]

### 3.3 SAF `UriDownloadTask` completion/deletion — **confirmed broken on Android** [V package source; U on-device]
- `download()` uses `UriDownloadTask(directoryUri: Uri.parse(locationUri))` on Android/iOS when a location is set (`:86-93`).
- `Task.filePath()` for a `UriTask`: asserts scheme `file` then calls `Uri.toFilePath()` (`bd/lib/src/task.dart:404-425`);
  docs: "the result of [Task.filePath] is undefined when using a URI" (`bd/lib/src/uri/uri_task.dart:68-69`) and
  "The `filePath` method on a `UriTask` will throw if the `directoryUri` or `fileUri` have a scheme other than `file`"
  (`bd/doc/URI.md:58`). Android's picker returns `content://` URIs (`uri_task.dart:55-60`), so completion throws
  (AssertionError in debug, `UnsupportedError` from `toFilePath` in release [U: Dart SDK behaviour]) → record never finishes.
  Even if it did, `PlaybackNotifier.load` plays `Uri.file(localPath)` (`playback_providers.dart:229-231`) and `delete()` uses
  `File(path).delete()` (`:128-138`) — neither works for `content://`; the package offers `FileDownloader().uri.deleteFile(uri)`
  (`bd/lib/src/uri/uri_utils.dart:164`).
- iOS: `pickDirectory` returns `file://` URIs (`uri_task.dart:61-63`), so completion works there [V docs]; persistence of access
  across launches without `persistedUriPermission` is doubtful [U].
- **Impact on this feature: none,** as long as auto downloads always use `DownloadTask` in app documents (brief 4.3) and promotion
  never moves the file. Manual SAF downloads are broken today regardless → open question Q2.

### 3.4 `localPath()` doesn't check the file exists — **still present** [V]
`download_service_io.dart:140-146` returns `record.filePath` without checking. Fix: `if (!File(path).existsSync())`
→ `unawaited(downloadRepository.delete(lectureId))` and return null (interface is sync). Matters more with auto files
(users may clear app storage). `FakeDownloadService.localPath` needs no change.

---

## 4. Settings placement — recommendation

**Current surfaces [V]:** `DownloadsPage` (`downloads_page.dart`) is a full-screen route over both shells (no mini player,
no tabs): a single `ListView` with (1) "Downloading (n)" + Cancel all (only while any run), (2) "Downloaded" + count, rows,
Delete all, (3) "Download location" + Change/Remove. No width constraint. No other settings page exists: autoplay is a toggle
inside the player controls (`ui/lib/src/screens/lecture_screen.dart:373-377`, bound in `lecture_page.dart`), the start screen is a
long-press on a tab (`main_scaffold.dart:38-45`, `text_shell_scaffold.dart:54-61`), and text-shell preferences live in the
reader toolbar / its own box. None of those is a better home; the user's lean (Downloads screen) is right.

**Recommendation: one entry row at the top of the Downloads page, opening an "Automatic downloads" sub-page.**

- **Entry row** — first child of the `ListView` in `downloads_page.dart:46-47`, above "Downloading", followed by a divider.
  `ListTile(leading: Icon(Icons.autorenew), title: 'Automatic downloads', subtitle: <status>, trailing: chevron)`.
  Status: `Off` · `On · 2 ahead · keeps up to 10 · Wi-Fi only` (no auto count here, see R/F7)
  (drop "Wi-Fi only" when off). Tap → `context.push('/downloads/automatic')`.
  *Why top, why a row:* the lists can be long (hundreds of rows; Delete all and location are already at the bottom), so a
  bottom section would be buried; a full inline section at the top (4 controls + a button) would push the user's actual
  downloads below the fold on phones. One row costs ~72 px and is the first thing seen.
  *Why no inline switch on the row:* turning it on without seeing what it does (and its Wi-Fi default) is a poor first contact,
  and a split tile adds complexity for a set-once setting.
- **Sub-page** `/downloads/automatic` — a child `GoRoute` of `downloadsRoute()` (`downloads_route.dart`), so both shells get it
  with no router edits; give it its own `redirect: kIsWeb ? '/' : null` too [U whether the parent's redirect already
  covers children in this go_router version — the explicit one is harmless]. App bar "Automatic downloads" with Back.
  Body centered with `ConstrainedBox(maxWidth: 600)` so it reads well on wide/desktop; phone is a plain list.
  Controls, top to bottom:
  1. Short explanation (body text): "Classes you listen to, and the ones after them, are saved on this device so they play without
     a connection. They don't appear in your downloads, and older ones are removed to make room."
  2. `SwitchListTile` **Automatic downloads** — subtitle "After 25 seconds of a class, save it and the next ones". Default off.
  3. **Download ahead** — `Slider` 0–5 (divisions 5), label/subtitle "2 classes after the one you're playing" ("Only the class
     you're playing" at 0). Default 2.
  4. **Keep up to** — `Slider` 2–20 (divisions 18), subtitle "10 classes; the oldest go first". Default 10.
  5. `SwitchListTile` **Wi-Fi only** — "Wait for Wi-Fi before downloading automatically". Default on.
  Rows 3–5 are **disabled (greyed) while the switch is off**, values kept. The silent cap `min(N, M−1)` is not shown (brief).
  6. Divider, then `OutlinedButton.icon(Icons.delete_sweep_outlined)` **Remove automatic downloads (n)** — n = all auto records
     (finished + in progress) from `autoDownloadRecordsProvider`; **enabled whenever n > 0, even with the feature off**
     (that's the point of keeping files on turn-off); disabled at 0. Asks first via `confirmRemoveDownloads(context, n)`
     (`download_actions.dart:219-244`, its copy fits). Then `removeDownloads(service, ids, {id: record})` (cancels in-progress,
     deletes finished — `bulk_download.dart:143-157`).
  7. Footnote (small text): "Classes you download yourself are never removed automatically."
- **Web:** nothing to do beyond the route redirect — `DownloadsAction` is already hidden (`download_actions.dart:19`) and
  `/downloads` redirects [V].
- **Layering:** the sub-page body is a pure widget → put it in `ui` (`ui/lib/src/screens/auto_download_settings_screen.dart`,
  values + callbacks in, test keys in `ui/lib/src/test_keys.dart`), bound by a page in `app_shell`
  (`app_shell/lib/src/pages/auto_download_settings_page.dart`). This deviates from the brief's "ui needs no change", because
  app_shell's CLAUDE.md says pure widgets belong in `ui`. The one-row entry on `DownloadsPage` stays inline like the rest of that page.

---

## 5. Implementation plan (current)

Hive indices [V current yaml]: `DownloadedLecture` nextIndex 6 → **`isAuto` = 6, `lastUsedAt` = 7** (yaml nextIndex → 8).
`AppSettings` nextIndex 2 → **`autoDownload` = 2, `autoDownloadLookAhead` = 3, `autoDownloadMaxKept` = 4,
`autoDownloadWifiOnly` = 5** (nextIndex → 6), assuming fields are declared in that order (hive_ce assigns by declaration order on
regeneration [U: confirm by reading the regenerated yaml]). `PlaybackState` is **not persisted** (Freezed only, no Hive) — no index.
Never hand-edit or hand-merge `hive_adapters.g.yaml`; rebase, then regenerate.

### Phase 0 — downloads fixes (prerequisite; separate commit or PR, see Q1)
Modify `packages/offline/lib/src/service/download_service_io.dart`:
- 3.1 re-read after await + try/catch in `_handleUpdate`.
- 3.2 `trackTasks()` + `resumeFromBackground()` in `init()`; prune against database **and** `allTasks()`.
- 3.4 `localPath` existence check.
- (3.3 per Q2.)
Tests: IoDownloadService talks to the `FileDownloader()` singleton, so not unit-testable as is; keep logic in small pure helpers
where possible (below). Docs: `packages/offline/CLAUDE.md` "IO implementation" bullets about `init()` and `localPath` (direction only).

### Phase 1 — `offline`: model, promotion, auto tasks
- `lib/src/models/downloaded_lecture.dart`: add `@Default(false) bool isAuto`, `DateTime? lastUsedAt` (after `progress`).
- **New** `lib/src/service/download_request.dart` (exported from `lib/offline.dart`): a pure function deciding what a
  `download(lecture, auto:)` call does given the existing record — `create` / `promoteFinished` / `promoteInProgress` / `touch` /
  `none`. Used by `IoDownloadService` and by `FakeDownloadService`, so the fake can't drift from the real rules.
- `lib/src/service/download_service.dart`: `download(Lecture lecture, {bool auto = false, bool wifiOnly = false})`.
- `lib/src/service/download_service_io.dart` `download()` (`:75-117`):
  - early return at `:76` replaced by the decision above.
  - create: `isAuto: auto` **on the first saved record** (`:104-113`). Auto → always `DownloadTask` in
    `applicationDocuments/lectures` (ignore SAF, `:86-102`), `requiresWiFi: wifiOnly`, `priority: 8` (manual stays default 5;
    0 = highest; "inconsistent across platforms", `bd/lib/src/task.dart:257-260`).
  - promote finished: `save(rec.copyWith(isAuto: false))`.
  - promote in progress: if `(await FileDownloader().taskForId(taskId))?.requiresWiFi ?? true`, build a new manual task,
    **save the record with the new `taskId` and `isAuto:false` first**, then `cancelTaskWithId(old)`, then `enqueue(new)`
    (otherwise the old task's `canceled` update, matched by taskId in `_handleUpdate`, deletes the record). Else just flip `isAuto`.
  - auto over existing auto: `save(rec.copyWith(lastUsedAt: now))`. Auto over manual: nothing.
- `lib/src/service/download_service_web.dart:36`: accept and ignore the params.
- Regenerate: `downloaded_lecture.freezed.dart`, `lib/hive/hive_adapters.g.dart`, `lib/hive/hive_adapters.g.yaml`.
- **New tests** (first `test/` dir in offline; add `flutter_test` to dev_dependencies if missing [U]):
  `test/legacy_downloaded_lecture_test.dart` (record written with fields 0–5 reads `isAuto:false`, `lastUsedAt:null`; model on
  `app_services/test/legacy_playback_position_test.dart`), `test/download_request_test.dart` (decision table).
- Update fakes: `app_core/test/playback_completion_test.dart:323` (`_NoopDownloadService.download` signature);
  `app_core/lib/src/testing/fake_download_service.dart` (`download(…, {auto, wifiOnly})` using the shared decision; keep
  `downloaded` ids list as is for `bulk_download_test.dart:71-86`; add a call log with flags, e.g. `requests`; `finish()` keeps
  `isAuto`; `initial:` may contain auto records). `_NoDownloads` (`just_audio_port_test.dart:325`) needs nothing.

### Phase 2 — settings fields
- `packages/data_models/lib/src/app_settings.dart`: add the four fields (brief 4.5 defaults). Regenerate
  `app_settings.freezed.dart`.
- `packages/app_services`: regenerate `lib/hive/hive_adapters.g.dart` + `.g.yaml` (no spec change).
  Add a legacy test: an `AppSettings` written with fields 0–1 reads the new defaults (extend an existing test file or new
  `test/legacy_app_settings_test.dart`).
- `packages/app_core/lib/src/providers/app_settings_provider.dart`: `setAutoDownload`, `setAutoDownloadLookAhead` (clamp 0..5),
  `setAutoDownloadMaxKept` (clamp 2..20), `setAutoDownloadWifiOnly`. Regenerate `app_settings_provider.g.dart`.
  Test: `app_core/test/app_settings_provider_test.dart` (clamping) with an in-memory `UserStateDataSource` fake.

### Phase 3 — app_core
- `lib/src/providers/offline_providers.dart` (+ `.g.dart`): `visibleDownloadsProvider`, `autoDownloadRecordsProvider`;
  `downloadIndexProvider` from visible; `lectureDownloadProvider` maps auto → null; doc comment on raw `allDownloadsProvider`.
- `lib/src/providers/playback_state.dart`: `String? seriesId`; set in `load()` next to `:212`, cleared by `stop()` (`:361-362`
  resets state to `const PlaybackState()` already). Regenerate `playback_state.freezed.dart`.
- **New** `lib/src/downloads/auto_download_policy.dart`: pure `idsToEvict(...)` + `effectiveLookAhead(n, m)` (brief 4.7).
- **New** `lib/src/downloads/auto_download_tracker.dart`: pure listened-time accumulator (brief 4.2), fed `PlaybackState`s.
- **New** `lib/src/downloads/auto_download_controller.dart` (+ `.g.dart`): keepAlive notifier `AutoDownloadController`
  (`autoDownloadControllerProvider`), `autoDownloadThresholdProvider` (25 s). Gate on `downloadsSupportedProvider` and
  `appSettings.autoDownload`. **While disabled it must not read `downloadServiceProvider` or `allDownloadsProvider`**: shell tests
  build the scaffold without a Hive box or with a fake (`text_shell/test/from_start_offer_test.dart`, `text_router_test.dart`,
  `downloads_entry_test.dart`), and the real service touches `FileDownloader()`. Walk uses `ref.read(nextLectureResolverProvider)`
  at walk time with `state.seriesId`; plans serialized on a `Future` chain; session "don't retry" set; completions via one-shot
  `getCompletions()`. Turning off: cancel in-progress auto records, keep finished. `autoDownloadMaxKept` drop while on → evict.
  Changing Wi-Fi only affects future tasks only (in-flight tasks keep their flag) — my call, not worth a question.
- Export new public pieces from `lib/app_core.dart` (controller + threshold + new providers; policy only if shells need it).
- Tests (`packages/app_core/test/`): `auto_download_policy_test.dart`, `auto_download_tracker_test.dart`,
  `auto_download_controller_test.dart` (FakeAudioPlayerPort override set from `playback_completion_test.dart`, `FakeDownloadService`
  + `allDownloadsProvider.overrideWith((ref) => fake.watchAll())`, fake `NextLectureResolver`, short threshold),
  `download_visibility_test.dart` (index/visible/badge exclude auto; promotion makes it appear; bulk summary treats auto as to-download).
  Existing `bulk_download_test.dart` should pass unchanged.

### Phase 4 — UI
- **New** `packages/ui/lib/src/screens/auto_download_settings_screen.dart` (+ export in `ui/lib/ui.dart`, keys in
  `ui/lib/src/test_keys.dart`), widget test in `ui/test/auto_download_settings_screen_test.dart`.
- **New** `packages/app_shell/lib/src/pages/auto_download_settings_page.dart` binding settings + `autoDownloadRecordsProvider`.
- `packages/app_shell/lib/src/router/downloads_route.dart`: child route `automatic` (+ path const).
- `packages/app_shell/lib/src/pages/downloads_page.dart`: `:28` → `visibleDownloadsProvider`; entry row at the top of the list.
- `packages/app_shell/lib/src/widgets/main_scaffold.dart`: `PageId.autoDownloads` (`:264-274`); in `build` add a lasting `ref.listen(autoDownloadControllerProvider, (_, __) {});` (see R1; a one-off `ref.read` is not enough).
- `packages/text_shell/lib/src/widgets/text_shell_scaffold.dart`: the same lasting `ref.listen` in `build` (R1).
- Tests: extend `text_shell/test/downloads_entry_test.dart` (auto record in the fake → no badge, not listed on Downloads,
  entry row opens the sub-page; Remove automatic downloads removes only auto). No app_shell `test/` dir exists [V]; the text shell
  tests mount the same Downloads page.

### Phase 5 — docs (direction only, per root CLAUDE.md)
- `packages/offline/CLAUDE.md` + `README.md`: auto vs manual records, promotion, auto always in app storage; also fix the stale
  line saying `lectureDownloadProvider`/`allDownloadsProvider` are "used by the UI" (`offline/CLAUDE.md:96-97`).
- `packages/app_core/CLAUDE.md` + `README.md`: invisibility rule (UI reads visible/index, never raw), controller is started by
  shells, completions via one-shot read.
- `packages/app_shell/CLAUDE.md`: the Downloads route now has an Automatic downloads sub-route.
- `packages/ui/CLAUDE.md` only if it lists screens by purpose.

### Merge-conflict hot spots
`offline_providers.dart` + `.g.dart`; `download_service_io.dart`; `downloads_page.dart`; `fake_download_service.dart`;
`main_scaffold.dart` (`PageId`, initState); `text_shell_scaffold.dart` initState; `playback_state.dart` + `.freezed.dart`;
`app_settings.dart` + `.freezed.dart`; both `hive_adapters.g.dart` / `.g.yaml` (regenerate, never merge by hand);
`packages/*/CLAUDE.md`. New logic in new files keeps the rest conflict-free.

---

## 6. Open questions (need the user)

- **Q1. Who fixes §3 and when?** 3.1 and 3.2 are hard prerequisites (3.2 would prune queued auto-downloads at every launch and
  orphan their files). I suggest a separate "downloads reliability" commit/PR first, on this branch or its own. OK?
- **Q2. Android custom download location (3.3).** Manual downloads to a user-picked folder can't complete on Android today
  (package source says `filePath()` throws for `content://`). Fix properly (store the `fileUri`, delete via
  `FileDownloader().uri.deleteFile`, and work out playback of `content://` — just_audio plays `Uri.file` today), or hide
  "Change location" on Android for now? Not needed for auto-downloads, which never use it.

## 7. Risks

- `background_downloader` `priority` is "inconsistent across platforms" (`task.dart:257-260`): auto tasks may not yield to manual ones.
- Wi-Fi-only auto tasks can wait a long time; until 3.2 is fixed they are lost across launches.
- First launch after the 3.2 fix: tasks from older builds aren't in the database; the `allTasks()` check keeps running ones, but
  ones that finished while killed stay orphaned (optional cleanup in §3.2).
- Users may expect **Delete all** to free all space; auto files remain (by design). Only the sub-page's Remove button shows their
  count (F7).
- A controller that touches downloads while disabled would break shell widget tests (no Hive / real `FileDownloader`); the gate in
  Phase 3 is load-bearing.
- go_router: the parent route's web redirect covers `/downloads/automatic` (verified in review, F9); no child redirect.
