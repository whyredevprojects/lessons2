# Review: auto-download plan (against master @ f128854)

Reviewer read the code directly. Package sources checked:
- `background_downloader` 9.5.4: `scratchpad/bd/src`. The sha256 of `bd.tar.gz` matches `pubspec.lock:96`.
- `riverpod` 3.2.1: downloaded from pub.dev into `scratchpad/rp`, matching the locked version (`flutter_riverpod` 3.3.1, `go_router` 17.2.2, `just_audio` 0.10.5).

No source code was modified.

---

## Findings

### F1. BLOCKER. §5 Phase 3/4 (controller start + `autoDownloadRecordsProvider`): a listener-less keepAlive controller pauses the stream it reads records from
- **Evidence (riverpod 3.2.1):**
  - `ProviderContainer.read` is `listen(...)` followed by `sub.close()` (`rp/lib/src/core/provider_container.dart:916-923`). The same happens for `WidgetRef.read`.
  - When an element goes from active to inactive (`isActive => listenerCount - paused > 0`, `element.dart:395`), `_onChangeSubscription` calls `onCancel()` (`element.dart:1106-1121`). That deactivates all of the element's own subscriptions (`element.dart:940-944`).
  - A stream provider whose only listener is deactivated goes inactive in turn, and its `onCancel` **pauses the underlying `StreamSubscription`** (`element.dart:174-179`).
- **Effect:** the plan starts the controller with a single `ref.read(autoDownloadControllerProvider)` (Phase 4, `main_scaffold.dart:33-35`, `text_shell_scaffold.dart:50`). It then has no listeners. Its `ref.listen(allDownloadsProvider / autoDownloadRecordsProvider)` gets deactivated, and the Hive `watchAll()` stream gets paused whenever the Downloads page or the sub-page is not open.
  - Eviction then works from a stale record list. Auto records created after the pause are neither counted toward M nor seen at all, so the rotation silently goes over M.
  - Playback notifications themselves still arrive: deactivation does not set `isPaused`, and `PlaybackNotifier` uses manual stream subscriptions. That is why tests that only drive playback would not catch this.
- **Correction:**
  1. At plan and eviction time, read records **synchronously from the source of truth**, not from a Riverpod stream value. Add a sync `List<DownloadedLecture> records()` (or `autoRecords()`) to `DownloadService`.
     - IO: `downloadRepository.getAll()`. Hive `put` updates memory synchronously, so this is never stale.
     - `FakeDownloadService`: its existing `records`.
     - `_NoDownloads` is covered by `noSuchMethod`. `_NoopDownloadService` needs one more method.
     - Note: `FakeDownloadService.downloadRepository` throws (`fake_download_service.dart:87`), so the controller cannot use `service.downloadRepository`.
  2. Also keep the brief's lasting `ref.listen(autoDownloadControllerProvider, (_, __) {})` in each scaffold's `build`, so the controller stays active.
  3. Add a controller test that starts the controller with `container.read` only, then adds records, and asserts that eviction sees them.

### F2. SHOULD-FIX (close to blocker for the "a class the user chose to keep can't be rotated out" rule). §5 Phase 3 eviction, turn-off cancel and "Remove automatic downloads": nothing re-checks `isAuto` at the moment of deleting or cancelling
- **Evidence:**
  - `IoDownloadService.delete` and `cancel` are unconditional (`download_service_io.dart:118-137`). `delete` awaits `file.exists()` before `downloadRepository.delete`.
  - The controller decides from a snapshot, and the plan walk awaits `findNext` and `getCompletions()` before evicting.
  - The settings page passes a snapshot map to `removeDownloads` (`bulk_download.dart:143-157`) after a confirm dialog.
- **Race:** the user taps Download on an auto class (promotion, `isAuto:false`) after the snapshot. Eviction, turn-off or Remove-auto then deletes or cancels a now-manual download. The brief's claim (4.7) that promotion makes this impossible only holds if the check is atomic.
- **Second race:** `cancel()` on a record that finished between snapshot and call deletes the record and **leaves the file orphaned**. `cancel` never deletes files (`:119-125`), which means unbounded storage.
- **Correction:** add `Future<void> removeAuto(String id)` (or `delete(id, {bool onlyAuto})`) to `DownloadService`. It does a sync `get`, then:
  - returns if the record is null or `!isAuto`;
  - if in progress: removes the record and cancels the task;
  - if finished: removes the record first, then deletes the file.

  The check and the record removal happen before any `await`, so a promotion either wins or finds no record (and downloads anew). Eviction, turn-off and Remove-auto use only this method. Implement the same in `FakeDownloadService`, and test "promote between snapshot and evict → not deleted".

### F3. SHOULD-FIX. §3.2 fix: an init/download ordering hole, and an existing one-call API
- **Evidence:**
  - `downloadServiceProvider` calls `service.init()` without awaiting it (`offline_providers.dart:28`). `download()` can run before `trackTasks()` completes.
  - A task enqueued before tracking starts is never written to the DB (`bd/lib/src/base_downloader.dart:1091`). After an app kill it is pruned at the next launch, unless it is still in `allTasks()`.
  - `FileDownloader().start({doTrackTasks, markDownloadedComplete, doRescheduleKilledTasks, autoCleanDatabase})` already does trackTasks → (reschedule after 5 s) → resumeFromBackground (`bd/lib/src/file_downloader.dart:564-585`).
- **Correction:**
  1. Keep a `_ready` completer in `IoDownloadService`, and await it at the top of `download`, `cancel` and `removeAuto`.
  2. In `init()`, take the in-progress snapshot **before** the first await (as today, `:64-67`), then `await FileDownloader().start(doRescheduleKilledTasks: false)`, then prune against `database.recordForId` **and** `allTasks()`.
  3. Mention that the tracking DB grows without bound unless `autoCleanDatabase: true` or `database.deleteRecordWithId` on terminal states. `cleanUp` defaults are 500 records / 10 days, `database.dart:140-149`; check that 10 days cannot drop a long-waiting Wi-Fi-only task's record. Prefer deleting the record on `complete/failed/canceled` in `_handleUpdate`.
- The diagnosis of 3.2 itself is correct (see "Checked and correct").

### F4. SHOULD-FIX. §5 Phase 3 controller: eviction outside a plan must protect the playing class; in-flight plans must stop when the feature is turned off
- **Evidence:**
  - The plan evicts on an `autoDownloadMaxKept` drop and at startup (brief 4.7) but says nothing about which ids are protected there.
  - At startup no window exists yet, and `restoreLast()` (`playback_providers.dart:320-343`) may just have loaded an auto file through `localPath` (`:229`). Deleting it makes Play fail.
  - Plans are chained on a Future and await `findNext` between steps. A plan in flight when the user turns the feature off would still enqueue.
- **Correction:**
  - `protectedIds` = `{playbackProvider.currentLecture?.id}` ∪ last computed window, for every eviction run.
  - Check `enabled` (and the generation of the setting) before each enqueue and before each eviction in a running plan.
  - Use `ref.listen(appSettingsProvider.select(...))`, not `ref.watch`, in `build`. A watch re-runs `build`, which repeats the startup eviction and re-subscribes on every slider move.

### F5. SHOULD-FIX. §5 Phase 1 promote-in-progress: the re-enqueued manual task and its priority
- **Evidence:** the plan re-enqueues only if the old task `requiresWiFi` (`taskForId(...)?.requiresWiFi ?? true`). Otherwise it just flips `isAuto`, so the promoted task keeps `priority: 8`. `cancelTaskWithId` emits `canceled` for the old id, and `_handleUpdate` matches by taskId (`:149-154`). The plan's "save new taskId first" ordering handles that correctly.
- **Correction:**
  - Always re-enqueue on promotion of a *queued* (not yet running) auto task, so it gets the manual priority. Or accept the lower priority and say so.
  - State explicitly that the re-enqueued task is a plain `DownloadTask` in app storage, not SAF. That matches the brief's "promoted file stays in app storage" and avoids the broken SAF path (3.3).
  - The 3.1 fix's "bail if `taskId != update.task.taskId`" is what makes this safe. Keep that coupling noted.

### F6. SHOULD-FIX. §6 tests: gaps that matter
Add:
- (a) a controller started via a single `read` still sees new records (F1);
- (b) promotion during eviction does not delete (F2);
- (c) a finished-while-cancelling record isn't orphaned (fake can't show file orphaning; test that `removeAuto` on a finished record deletes rather than cancels);
- (d) startup eviction never removes `currentLecture` (F4);
- (e) turning off mid-plan enqueues nothing more;
- (f) existing shell widget tests still pass with the controller started.

  The text_shell tests override `playbackProvider` with `_HangingPlayback` / `_Playback` (`from_start_offer_test.dart:168`, `downloads_entry_test.dart:66`). The controller must only `listen` to it, and must not call notifier methods when disabled.

### F7. NIT. §4 entry-row subtitle "Off · 3 classes still saved"
Brief 4.5 says the Remove button is "the one place auto-downloads are acknowledged". The row subtitle is a second place. It is harmless, but it deviates from the brief. Show just `Off` / `On · …` and keep the count on the sub-page, or get the user's OK.

### F8. NIT. §4 layering
`DownloadsPage` itself is an app_shell page with inline widgets, not a `ui` screen (`downloads_page.dart:105-189`). The sub-page can follow the same precedent, which saves a `ui` screen, exports, keys and a separate test. The plan's `ui` split is also fine (app_shell CLAUDE.md "Do not: add pure widgets here"). Pick one and don't do both.

### F9. NIT. §4 / §7 go_router redirect
In go_router a route-level `redirect` on the parent runs for any match that includes it, so `/downloads/automatic` is already covered by the parent's `kIsWeb ? '/' : null` (`downloads_route.dart:15`). An explicit child redirect is harmless but unnecessary. Drop the [U] risk.

### F10. NIT. §5 Phase 2 setters
`AppSettingsNotifier` setters copy from `state`, which is updated asynchronously through `watchAppSettings` (`app_settings_provider.dart:18, 31-35`). Two different fields changed before the stream echoes (switch, then slider) can lose one.
- Update from `dataSource.appSettings` (the sync current value) instead.
- Bind sliders with `onChangeEnd` so drags don't write on every tick.

### F11. NIT. §5 Phase 3 Wi-Fi-only change
"Affects future tasks only" means that turning Wi-Fi-only **off** leaves already-queued auto tasks waiting for Wi-Fi, which users won't expect. Either re-enqueue queued auto tasks on that change, or keep the behaviour and document it.

### F12. NIT. §2 performance
Every auto progress tick re-emits `allDownloadsProvider`, which rebuilds `visibleDownloadsProvider` (a new List each time) and the Downloads page. Negligible, but `visibleDownloadsProvider` could compare the filtered list (`listEquals`) before emitting.

### F13. NIT. §5 Phase 1 tests
`offline/pubspec.yaml` has no `flutter_test` (confirmed; it was [U] in the plan). A Hive temp-dir test needs `Hive.init(tempDir)` plus `registerAdapters()`, not `initOfflineHive()`, which uses `hive_ce_flutter` paths.

---

## Checked and found correct

- **§0 summary of 04dd251:** routes (`app_router.dart:21`, `text_router.dart:29`), `/settings/downloads` redirect (`lecture_library_route.dart:24-27`), web redirect (`downloads_route.dart:15`), `DownloadsAction` + badge (`download_actions.dart:14-31`).
- **§2 coverage is complete.** Every consumer grepped in `packages/` and `apps/`:
  - `allDownloadsProvider`: only `downloads_page.dart:28` plus the index and tests.
  - `downloadIndexProvider`: `chapter_reader_page.dart:434`, `series_page.dart:30`, `download_actions.dart:62, 114, 136, 138, 158`, `lecture_tile.dart:30`, `activeDownloadCount`.
  - `lectureDownloadProvider`: no consumers.
  - Service method callers: `download_actions.dart:76, 83-84`, `bulk_download.dart:124, 137, 152-154`, `downloads_page.dart:122, 140, 166, 181`, `playback_providers.dart:229` (`localPath`, intended to include auto).

  With the index and DownloadsPage moved to the visible list:
  - Cancel all, Delete all, row remove, bulk Cancel and Remove-all, and lecture-page cancel/delete only see manual records.
  - Every Download path (button, bulk `queueDownloads`) goes through `service.download(l)` and so promotes.
  - `ui`'s `DownloadButton` shows delete only for `downloaded` (`download_button.dart:38, 67`).
- **§3.1:** race present exactly as cited (`download_service_io.dart:161-168`). The progress branch has no await between read and write. The fix (re-read + taskId check + try/catch) is right.
- **§3.2 diagnosis:**
  - `_consumeUpdateTaskInDatabase` gates on `trackedGroups` (`bd base_downloader.dart:1091`), which is filled only in `trackTasks` (`:586-588`).
  - The repo never calls `trackTasks` / `start` / `resumeFromBackground` (grep).
  - `markDownloadedComplete` skips `UriDownloadTask` on Android (`:593-596`).
  - `resumeFromBackground` → `retrieveLocallyStoredData` (`:211-233`).
  - Stale DB records of old (cancelled or promoted) taskIds that `markDownloadedComplete` re-emits are harmlessly ignored, because `_handleUpdate` matches by taskId.
- **§3.3 / §3.4:** code matches (`:86-93`, `:128-138`, `:140-146`). Leaving 3.3 out of scope for auto (app storage only) is right.
- **Hive (§5):**
  - `offline/lib/hive/hive_adapters.g.yaml` DownloadedLecture typeId 10, nextIndex 6.
  - `app_services/lib/hive/hive_adapters.g.yaml` AppSettings typeId 6, nextIndex 2.
  - Generated readers apply `@Default` for missing fields (`app_services hive_adapters.g.dart:183-184`), so the planned indices (6/7 and 2–5) are correct.
- **Regen list:**
  - offline: `downloaded_lecture.freezed.dart`, `hive_adapters.g.*`;
  - data_models: `app_settings.freezed.dart` (no `.g.dart` exists);
  - app_services: adapters;
  - app_core: `offline_providers.g.dart`, `playback_state.freezed.dart`, the new controller `.g.dart`, `app_settings_provider.g.dart`;
  - app_shell and text_shell: none.
- **Fakes:**
  - `implements DownloadService`: `_NoopDownloadService` (`playback_completion_test.dart:323`, explicit `download` → signature change), `_NoDownloads` (`just_audio_port_test.dart:325`, `noSuchMethod`), `FakeDownloadService` (`fake_download_service.dart:13`), plus the IO and web impls.
  - Add F1/F2's new methods to the first and third.
- **§1 line citations spot-checked and accurate:** `playback_providers.dart:64/212/301/361`, `main_scaffold.dart:31-35`, `text_shell_scaffold.dart:40-52`, `text_playback.dart:400-430`, `PageId` `main_scaffold.dart:264-274`, `downloads_page.dart:46-47`.
- **Tracker inputs (brief 4.2) vs. actual emissions:**
  - Position comes from `just_audio` `positionStream`, periodic while playing, in audio time.
  - `isLoading` is true from `load()` entry and on loading/buffering (`playback_providers.dart:104-109, 217`).
  - `speed` changes only via `setSpeed` (`:380-383`; just_audio keeps speed across sources, so this stays accurate).
  - `load()` does **not** reset `position`: the first state of a new lecture carries the old position. The "reset on lecture change" plus the `0 < d <= 2s·max(1,speed)` clamp absorbs that.
  - `restoreLast` loads paused, so it never counts.
  - The design holds.
- **Riverpod cycles:**
  - The controller reads playback, settings, resolver, service and user state.
  - None of those reads the controller.
  - `TextNextLectureResolver` reads only text-shell providers and content.
  - There is no cycle. Not starting the controller from `PlaybackNotifier` is right.
- **Disabled path:** the shell tests' `_UserState` fakes provide `appSettings` / `watchAppSettings`. A controller that, while disabled, only watches settings + `downloadsSupported` and listens to playback won't break them, provided it touches neither `downloadServiceProvider` nor `getCompletions` (which `noSuchMethod`-throws in those fakes).
- **§4 placement:**
  - A child `GoRoute` of `downloadsRoute()` reaches both shells with no router edits.
  - `context.push` from DownloadsPage gives a correct Back.
  - The web Downloads action is hidden (`download_actions.dart:19`).
  - There is no other settings surface in either shell, which I confirmed.
  - A top row plus a sub-page is a sound choice. I see no clearly better, simpler option. A collapsed inline section at the top is the only real alternative, and it is not simpler.
- **Phasing:** 0 → 5 order is right. Docs are direction-only and the targets are right, including fixing the stale `offline/CLAUDE.md` line about `lectureDownloadProvider`. App_core CLAUDE.md should also gain "the controller must stay listened (F1)" as an invariant.
- **Product decisions (brief §1/§8):** nothing in the plan contradicts them, apart from the F7 nit.
