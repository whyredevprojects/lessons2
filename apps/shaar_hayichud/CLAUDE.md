# CLAUDE.md — apps/shaar_hayichud

A second runnable Flutter app in the monorepo. Plays real Shaar HaYichud class
audio from the `media.shaarhayichudresources.com` CDN, using the class catalog
published by
[shaar-hayichud-sections](https://github.com/yringler/shaar-hayichud-sections).

## Purpose

The app is about the book: it runs on the **text shell**
([`packages/text_shell`](../../packages/text_shell/CLAUDE.md)), so it opens on
Shaar HaYichud's text, plays aligned classes from its lines, and keeps the
whole class catalog (the lecture library from `app_shell`) as a secondary
Classes tab. Content comes from a `ShaarHayichudContentDataSource` built from
the published v1 catalog (`/data/v1/catalog.json`) and a
`PublishedTextSource` over the published chapters and alignments. The text
is laid out by its sections
([`packages/text_sections`](../../packages/text_sections/CLAUDE.md)),
declared to have labels; further reading features (the study guide) are
added as extensions in `bootstrap.dart`, not in the shell.

## Where content comes from

- **Source of truth is shaar-hayichud-sections** (`data/classes.txt` there).
  Titles, ordering, folders and durations are edited and validated in that
  repo, not here. This app has no parser or duration tooling of its own.
- Nothing from that repo is copied here. Two pub.dev packages it publishes
  carry it, and the workspace `pubspec.lock` pins both:
  - `shaar_hayichud_data`: the models and loader (also used by
    `packages/text_shell`). Upgrade it to pick up schema or loader changes.
  - `shaar_hayichud_snapshot`: the bundled data (catalog, chapter text,
    chapter alignment indexes, `snapshot.txt`) as assets, loaded with
    `rootBundle.loadString(snapshotAsset(path))`. Bundled so first launch and
    offline use show content.
- To work against a local sections checkout (unreleased schema changes or
  data), add a git-ignored `pubspec_overrides.yaml` at the workspace root
  with `path:` overrides to its `packages/dart` and `packages/snapshot`
  (generate the models and build the snapshot there first; see their
  READMEs). For an unreleased change in a preview deploy, publish a
  prerelease from sections instead: overrides are not committed.

## Startup and refresh

Startup never waits on the network. `lib/bootstrap.dart` builds content from
the last cached network copy (a Hive box) if it is valid, otherwise from the
bundled snapshot, then fetches the live catalog in the background and caches
it for the **next** launch. Content is not swapped mid-session, so open pages
and the play queue never change under the user. A 404 (e.g. before the
endpoint is deployed), offline, timeout or invalid body is ignored.

## Key files

- `lib/src/shaar_hayichud_content.dart` — maps a catalog to nav tags, series,
  lectures and top-level items.
- `lib/src/catalog_loader.dart` — cache-or-bundled load plus background
  refresh.
- `lib/src/shaar_hayichud_content_data_source.dart` — `ContentDataSource`
  over the mapped content.
- `lib/src/outline_topics_source.dart` — class topics for the player, from
  the published (auto-generated) outlines.
- `lib/bootstrap.dart` — inits Hive, loads content, calls `runApp`.

## ID stability (do not break)

Favorites, recents, playback positions and downloads are persisted against
IDs. Catalog `#`/`##`/`###` section IDs become nav tag / series IDs as-is,
top-level items are `top_<id>`, and lecture IDs are the catalog lecture ID
(the filename unless the catalog gives an explicit `@` ID). The mapping must
never derive or rewrite IDs.

`test/legacy_id_parity_test.dart` checks the bundled snapshot against
`test/fixtures/legacy_ids.json`, a frozen dump of every ID the retired
`data.txt` parser produced. Adding content is fine; a failing check means
saved user state would be orphaned.

## Releases

Store builds come from GitHub Actions workflows started by hand
(Actions tab → Run workflow): `.github/workflows/android.yml` (Google Play)
and `.github/workflows/ios.yml` (TestFlight, signed by fastlane in
`ios/fastlane/`), and their closed-beta twins; all four call the reusable
`_android.yml` / `_ios.yml` with a release channel. The README's Android and iOS sections cover running them
and the one-time store and GitHub setup.

- **Closed beta:** every build has the study guide, reading the public
  edition (`/data/v1/study/`: the series whose teacher allowed publication).
  The study beta (every series, from `/data/study-beta/v1/study/`) ships only in
  `closed-beta` builds (`android-closed-beta.yml` to Google Play's `alpha`
  track, reserved for it; `ios-closed-beta.yml` to TestFlight's internal
  testers) and branch previews. The flag is a compile-time constant from
  `packages/feature_flags`, set only by `tool/ci/flutter_build.sh` and
  checked in every built artifact by `tool/ci/verify_gate.sh`. Never read
  build flags elsewhere, never run `flutter build` in a workflow directly,
  never name `StudyEdition.beta` outside `if (studyBetaEnabled)`, and never
  give the study guide assets. The README's "Closed beta" explains every layer and how to cut one.
- **Bundled data:** before a store release, cut a snapshot in
  shaar-hayichud-sections (push a `shaar_hayichud_snapshot-v1.<YYYYMMDD>.<n>`
  tag; its `packages/snapshot/README.md`), then run
  `dart pub upgrade shaar_hayichud_snapshot` here and commit `pubspec.lock`.
- **Version:** bump the version name in `pubspec.yaml` for a new store
  release. The build number is the workflow's run number plus 59 (the first
  run is 60, past the numbers earlier builds took), not set here.
- **Release notes:** `release_notes.json` is what Google Play shows as
  "What's new" (the Android workflow publishes it with the build; App Store
  notes are entered when submitting in App Store Connect). Keep it current.
  When a change a user would notice lands, add a line for it in the same PR,
  written for listeners, not developers.
  - **Size:** at most 500 characters per language, Google Play's limit and
    the strictest of the stores. The workflow fails before uploading if a
    language is over.
  - **Order:** newest at the top. When a new line would go over the limit,
    merge or drop the oldest lines at the bottom.
  - **New version:** when the version is bumped after a release has
    shipped, start over with that version's changes.

## Running

```sh
cd apps/shaar_hayichud
flutter run            # or: flutter build web --release --wasm
flutter test
```
