# Brief: automatic downloads (auto-download + rotation)

Status: **design only, not started.** Written against `master` @ `95e93d7`. Another agent
has been working on downloads/settings since then — **rebase first and re-check every
file reference below** before relying on it. Product decisions are final (section 1);
section 8 lists what was decided and what was deferred.

## 1. Product requirements (decided)

- When the user has heard **25 s of audio** of a class (audio time, regardless of playback
  speed; not just a tap or load), automatically download **that class plus the next N**.
- **Download ahead (N):** 0–5, default 2.
- **Keep up to (M):** 2–20, default 10. The minimum of 2 guarantees room for at least
  one class beyond the one being listened to. Beyond M, auto-downloads are deleted (rotation).
- **Feature default: off.** **Wi-Fi only: on** by default.
- **Auto-downloads are invisible in the UI.** Every surface that shows download state
  (lecture page button, downloaded-content list) treats an auto-downloaded class as
  **not downloaded**. Playback still uses the local file silently.
- **Tapping Download on an auto-downloaded class promotes it to a manual download.** The
  file is already there, so it shows as downloaded immediately and is now permanent.
- **Manual downloads never count toward M and are never auto-deleted.**
- **Turning the feature off keeps existing auto-downloads** (they keep rotating out only
  if the feature is turned back on; a settings button can clear them).
- **Text shell:** look-ahead stops at the end of the chapter, same as autoplay. Looking
  past the chapter is explicitly out of scope for now.

## 2. Current state (verified)

- No auto-download concept exists anywhere in the repo or its history.
- `DownloadService` (`packages/offline/lib/src/service/download_service.dart`) — manual
  `download / cancel / delete / localPath`. IO impl uses `background_downloader`; web impl
  is a browser `<a download>` and has no managed files.
- `DownloadedLecture` (`packages/offline/lib/src/models/downloaded_lecture.dart`), Hive
  box `offline_downloads`, keyed by `lectureId`, typeId 10. No auto/manual marker.
- `AppSettings` (`packages/data_models/lib/src/app_settings.dart`) holds only
  `startDestination` and `autoplayNext`; reactive via `AppSettingsNotifier`
  (`packages/app_core/lib/src/providers/app_settings_provider.dart`).
- "Next class" = `nextLectureResolverProvider` (`NextLectureResolver.findNext`). Default is
  `NextLectureFinder`; `text_shell` overrides it to stay inside the followed chapter.
- `PlaybackNotifier` (`packages/app_core/lib/src/providers/playback_providers.dart`)
  exposes `isPlaying`, `position`, `isLoading`, `speed`, `currentLecture`. The series the
  class is played in is **private** (`_currentSeriesId`), not on `PlaybackState`.
- UI consumers of download state (at time of writing): `lectureDownloadProvider` in
  `app_shell/lib/src/pages/lecture_page.dart` and `allDownloadsProvider` in
  `app_shell/lib/src/pages/download_settings_page.dart`. Both come from
  `app_core/lib/src/providers/offline_providers.dart`.
- The only settings-like page is `download_settings_page.dart` (`/settings/downloads`),
  reached from the Downloads app-bar action (hidden on web). `text_shell` mounts the same
  lecture-library routes in its Classes tab, so one page covers both shells.

## 3. Pre-existing issues in `download_service_io.dart` that this feature depends on

Coordinate with whoever owns downloads — fix these first or confirm they're already fixed.

1. **Lost-update race in `_handleUpdate`** (verified). On `TaskStatus.complete` it
   snapshots the record, `await`s `task.filePath()`, then saves `snapshot.copyWith(...)`.
   A promotion to manual (or `lastUsedAt` touch) made during that await is overwritten —
   a promoted class would silently revert to auto and could be deleted. Fix: re-read the
   record after the await.
2. **`init()` pruning** (verified code; behaviour to confirm). It deletes in-progress
   records whose task isn't found via `FileDownloader().database.recordForId`, but nothing
   calls `FileDownloader().trackTasks()`. If the database is only populated when tracking
   is enabled (check the `background_downloader` docs for the pinned version), every
   in-progress record is wiped on startup and files that finish in the background are
   orphaned.
3. **SAF (`UriDownloadTask`) completion/deletion** (unverified). `filePath()` on a URI task
   with a non-`file` scheme throws per the package docs; `delete()` uses
   `File(path).delete()`, which can't remove `content://` files.
4. **`localPath()` doesn't check the file exists** (unverified). A file deleted outside
   the app makes playback fail instead of falling back to streaming. Fix: if missing,
   delete the record and return null.

## 4. Design

### 4.1 Package placement (no boundary changes)

| Piece | Package |
|---|---|
| `isAuto`, `lastUsedAt` on `DownloadedLecture`; `download(..., {auto, wifiOnly})` with promotion | `offline` |
| Settings fields | `data_models` (+ regenerated adapter in `app_services`) |
| Setters | `app_core` `AppSettingsNotifier` |
| Hiding auto records from UI-facing providers | `app_core` `offline_providers.dart` |
| `seriesId` on `PlaybackState` | `app_core` |
| Listening tracker, look-ahead walk, eviction policy, controller provider | `app_core` — **new files** (`auto_download_*.dart`) to minimise merge conflicts |
| Settings section, starting the controller | `app_shell` (+ start it in `text_shell`'s scaffold) |

`ui` needs **no change** — because auto-downloads are invisible, there's no new
`DownloadStatus`. `app_core` imports no shell. The look-ahead reads
`nextLectureResolverProvider`, so it inherits the text shell's chapter rule for free.

### 4.2 Trigger: 25 s of audio heard

**Accumulate small forward position deltas while playing** — no wall-clock timer.

Controller does `ref.listen(playbackProvider, ..., fireImmediately: true)` and keeps
`(lectureId, lastPos, listened, fired)`:

- Lecture changed → reset `listened = 0`, `lastPos = null`, `fired = false`; ignore the
  first tick (resume/`startAt` jumps from 0 to the saved offset).
- On each state with `isPlaying && !isLoading && error == null`:
  `d = position - lastPos`; if `0 < d <= 2s × max(1, speed)` add `d` to `listened`.
  Always set `lastPos = position`.
- `listened >= threshold && !fired` → `fired = true`, run the plan (4.5).

Position is in audio time, so this counts audio heard: at 2× it fires after ~12.5 s of
wall time — that's the intended behaviour. Pausing keeps the count (pause/resume within
the same class still adds up). Seeks don't count (forward jump exceeds the clamp,
backward is negative); buffering adds nothing; `restoreLast()` loads paused so it never
fires. No `Timer`, so tests are deterministic with
`FakeAudioPlayerPort.emitPlaying/emitPosition`.

Threshold behind `autoDownloadThresholdProvider` (default 25 s, overridable in tests).
Not a user setting.

### 4.3 Data model and the download call

`DownloadedLecture`:

```dart
@Default(false) bool isAuto,   // next free Hive index (6 at time of writing)
DateTime? lastUsedAt,          // LRU key; falls back to downloadedAt
```

- Bool, not an enum: no new adapter/typeId to collide with the other agent.
- Old records read as `isAuto: false` (correct — all existing downloads are manual).
  Downgrades are safe (old adapter ignores unknown indices).
- **Don't** change typeId 10, existing field indices, the box name, or the `lectureId` key.
- **Rebase, then regenerate** (`melos run build_runner`). Never hand-merge
  `hive_adapters.g.yaml`; if the other agent also added fields, indices must not collide.
- Add `packages/offline/test/legacy_downloaded_lecture_test.dart`, modelled on
  `packages/app_services/test/legacy_playback_position_test.dart`.

`DownloadService.download(Lecture lecture, {bool auto = false, bool wifiOnly = false})` —
the flag must be on the **first** saved record (setting it afterwards races
`_handleUpdate`). IO behaviour:

- **No record:** create one with `isAuto: auto`. Auto downloads always use `DownloadTask`
  in app documents storage (ignore the SAF location — a rotating cache belongs in private
  storage and sidesteps issue 3.3), with `requiresWiFi: wifiOnly` and a lower `priority`
  than manual downloads.
- **Record exists, manual call, record is auto → promote:**
  - finished → `save(rec.copyWith(isAuto: false))`. Done — UI shows "downloaded" at once.
  - still in progress → set `isAuto: false`; if the task was queued Wi-Fi-only, cancel it
    and re-enqueue as a normal manual download (the user asked for it now, possibly on
    cellular). UI then shows normal download progress.
  - A promoted file stays in app storage even if the user chose a custom (SAF) download
    location. Acceptable; note it in docs.
- **Record exists, auto call:** if auto, touch `lastUsedAt`; if manual, do nothing.
- **Record exists, manual call, record is manual:** unchanged from today.
- Web impl accepts and ignores the params.
- Update the `implements DownloadService` fakes in `app_core/test/playback_completion_test.dart`
  and `app_core/test/just_audio_port_test.dart`.
- `localPath()` is **unchanged in meaning**: it returns the file for auto and manual
  records alike, so playback uses auto-downloads offline.

### 4.4 Invisibility in the UI

Filter in `app_core/lib/src/providers/offline_providers.dart` so the UI can't get it wrong:

- `lectureDownloadProvider(id)` → emits `null` when the record is auto (UI renders
  "not downloaded"; tapping Download calls `download(lecture)` → promotion → the record
  becomes manual → the provider emits it → "downloaded").
- `allDownloadsProvider` → manual records only.
- New `autoDownloadRecordsProvider` (or read the repository directly in the controller)
  for the controller and the settings counter.

Delete from the lecture page only ever targets visible (manual) records, so it can't
remove an auto file by accident.

### 4.5 Settings

Add to `AppSettings` (same pattern as `autoplayNext`):

```dart
@Default(false) bool autoDownload,
@Default(2)     int  autoDownloadLookAhead, // clamp 0..5
@Default(10)    int  autoDownloadMaxKept,   // clamp 2..20
@Default(true)  bool autoDownloadWifiOnly,
```

Setters on `AppSettingsNotifier` clamp. **Effective look-ahead = `min(N, M − 1)`**, applied
silently (the current class always takes one slot). With M ≥ 2, any N ≥ 1 always yields
at least one class ahead. Regenerate `data_models` and
`app_services`.

UI — new "Automatic downloads" section on `DownloadSettingsPage` (hidden on web):

- Switch: Automatic downloads (off by default)
- Download ahead: 0–5
- Keep up to: 2–20
- Switch: Wi-Fi only (on by default)
- Button: Remove automatic downloads (n) — the one place auto-downloads are acknowledged;
  shows the count so storage use isn't a mystery.

The downloaded-content list shows manual downloads only (via the filtered provider).

### 4.6 Plan run (on trigger)

Run plans one at a time (chain on a `Future`) so fast lecture switches don't overlap.

1. **Walk**: window = `[current]` + up to effective N via repeated
   `ref.read(nextLectureResolverProvider).findNext(cursor, seriesId: ...)`. Stop on null,
   on a repeat (`seen` set), on a lecture with no representations, or on any thrown error
   (offline). Read the resolver at walk time, not cached.
2. **Evict** to make room (4.7).
3. **Enqueue** each window lecture: `download(l, auto: true, wifiOnly: settings.wifiOnly)`.
   Existing auto records get `lastUsedAt` touched; manual ones untouched.

Look ahead regardless of the autoplay setting (people still tap "next" by hand).

Session "do not retry" set (in memory): auto-enqueued ids that later vanished (failed,
cancelled) are skipped as look-ahead for the rest of the session; prevents retry storms
offline.

### 4.7 Eviction (pure function, `app_core/lib/src/offline/auto_download_policy.dart`)

```dart
List<String> idsToEvict({
  required List<DownloadedLecture> records,
  required Set<String> protectedIds,  // current + window
  required Set<String> completedIds,
  required int maxKept,
});
```

- Counted toward M: every `isAuto` record, including in-progress.
- Evictable: `isAuto`, finished (`taskId == null`), not protected. Manual (including
  promoted) never touched; in-progress never evicted (temporary overage OK, fixed next run).
- Order: completed classes first, then `lastUsedAt ?? downloadedAt` oldest first.
- All protected → evict nothing.
- Runs: in each plan; when `autoDownloadMaxKept` drops while enabled; once at controller
  startup while enabled. **Never runs while the feature is off** (auto files are kept).
- Delete via `downloadService.delete(id)` only.
- Completions via one-shot `userStateDataSource.getCompletions()` — **not**
  `completedLectureIdsProvider` (preserve the single-watcher invariant in app_core's CLAUDE.md).

Because protected = current + window and promotion removes a class from the pool, the
"class I'm on / about to hear gets deleted" case can't happen, and a class the user
chose to keep can't be rotated out.

### 4.8 Riverpod wiring

- `autoDownloadProvider` (keepAlive notifier) in app_core; state = current protected window.
- Gated by `autoDownloadSupportedProvider` (`!kIsWeb`, overridable).
- Listens to `playbackProvider` and to `appSettingsProvider.select(...)` for
  enable/max-kept changes.
- Turning off: stop tracking, cancel in-flight auto tasks, **keep finished auto files**.
- **Don't** start it from `PlaybackNotifier` (cycle + switches it on in every playback
  test). Start it from the shell roots next to their `restoreLast()` calls, with a lasting
  `ref.listen(autoDownloadProvider, (_, __) {})` in `build`:
  `AppShellWrapper` (`app_shell/lib/src/widgets/main_scaffold.dart`) and
  `TextShellScaffold` (`text_shell/lib/src/widgets/text_shell_scaffold.dart`).
- Add `String? seriesId` to `PlaybackState`, set in `load()`, cleared in `stop()`;
  regenerate freezed. Needed so the walk resolves "next" correctly inside a series.

## 5. Edge cases

| Case | Handling |
|---|---|
| User taps Download on an auto-downloaded class | Promoted to manual; shows downloaded immediately; leaves rotation. |
| …while it's still auto-downloading (Wi-Fi only, on cellular) | Promoted; Wi-Fi-only task cancelled and re-enqueued as manual. |
| Class to evict is playing / in window | Protected. |
| Class mid-download | Counted, never evicted. |
| File deleted outside the app | `localPath` existence check → record removed, stream instead; re-downloaded next plan if still in window. |
| Web | Feature unsupported; settings section hidden. |
| Cellular | Per-task `requiresWiFi` (don't use the global `requireWiFi` — it would gate manual downloads too). |
| Custom (SAF) download location | Auto downloads always go to app storage; manual keep the chosen location. |
| Feature turned off | No new downloads, in-flight auto cancelled, finished auto files kept (and still used for playback). |

## 6. Tests

- `auto_download_policy_test.dart`: manual ignored, in-progress never evicted, protected
  never evicted, completed-first then LRU, `lastUsedAt` fallback, all-protected → none,
  effective look-ahead `min(N, M−1)`.
- Tracker via `FakeAudioPlayerPort` with the override set from
  `playback_completion_test.dart` + short threshold: fires once after threshold; counts
  audio time at 2× (not wall time); seek doesn't count; paused ticks don't count; pause
  and resume keeps the count; lecture switch resets; paused `restoreLast` never fires;
  loading doesn't count.
- Walk: fake `NextLectureResolver` — current + N chained calls, stops on null/repeat/throw,
  uses `PlaybackState.seriesId`.
- Visibility: `lectureDownloadProvider` emits null for an auto record and the record once
  promoted; `allDownloadsProvider` excludes auto.
- Controller end-to-end with a recording fake `DownloadService` over a real
  `DownloadRepository` (Hive in a temp dir, or give the repository an injectable `Box`):
  enqueue calls, eviction deletes, nothing when disabled, no eviction when disabled.
- Legacy-record adapter test in `offline`. If the promotion rule lives in
  `DownloadRepository` (e.g. an `upsertForDownload`), test it there with Hive, since
  `IoDownloadService` calls `FileDownloader()` directly.

## 7. Phases

0. Rebase; resolve section 3 with the downloads owner (3.1 is a hard prerequisite).
1. `offline`: model fields + regen + legacy test; `download(..., {auto, wifiOnly})` with
   promotion, app-storage + `requiresWiFi` + priority for auto; web impl; update fakes.
2. Settings fields + regen + clamped setters + test.
3. `app_core`: filtered UI providers; `PlaybackState.seriesId`; policy + tests;
   supported/threshold providers; tracker, walk, controller + tests.
4. UI: settings section on `DownloadSettingsPage`; start the controller in both shell roots.
5. Docs: `offline`, `app_core` (and `app_shell` if needed) CLAUDE.md/README — direction
   only, per the root doc policy (auto vs manual semantics, invisibility rule, promotion).

## 8. Decisions log

| Question | Decision |
|---|---|
| Default on/off | Off; Wi-Fi only on |
| Threshold | 25 s of audio heard, regardless of speed |
| Download the current class | Yes |
| Text shell look-ahead past chapter end | No (deferred) |
| "Keep up to" minimum | 2 (off is the separate switch), so there's always room for one class beyond the current one; look-ahead silently capped to M−1 |
| Turning the feature off | Keep existing auto-downloads |
| How the user keeps an auto-download | Auto-downloads are invisible; tapping Download promotes it to manual instantly |
