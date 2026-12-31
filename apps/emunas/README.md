# emunas

Flutter app for the shiurim of Harav Moshe Wolfson zt"l: the English and
Yiddish classes by parsha, zman and series, with notes on each. Everything
but the audio is in the app.

```sh
cd apps/emunas
flutter run
flutter test
flutter build web --release --wasm
```

## The data

The catalog and notes come from the
[emunas](https://github.com/whyredevprojects/emunas) repository, through two
pub.dev packages: [emunas_data](https://pub.dev/packages/emunas_data), the
models, and [emunas_snapshot](https://pub.dev/packages/emunas_snapshot), the
files. `pubspec.lock` pins the snapshot an app build ships; to ship newer
data, run `flutter pub upgrade emunas_snapshot`. To try data that isn't
published, build it (that repository's `dart/README.md`) and point a
git-ignored `pubspec_overrides.yaml` at this workspace's root to it.

### The Tanya

The text comes from the pub.dev package
[seforim_offline](https://pub.dev/packages/seforim_offline); the app's
pubspec lists the one book it ships. The times at which classes read its lines
are in `emunas_snapshot`.

## Web preview

A pull request that touches this app or a package gets a preview at
`https://emunas-pr-<number>.lessons2.pages.dev`
(`.github/workflows/emunas-preview.yml`).

## Icon

`store/logo.svg` is the master: change the logo there. Then

```sh
node tool/render_icons.cjs       # assets/icon/ and the Play icon (needs Playwright)
dart run icons_launcher:create   # every platform's sizes
```

Two pictures hold copies of its paths, to change by hand: the status bar icon
(`android/app/src/main/res/drawable/ic_stat_sefer.xml`) and
`store/feature-graphic.svg`, which `render_icons.cjs --feature-graphic` draws
on a computer that has the Georgia font.

## Releasing to Google Play

The app's ID is `com.emunas.app`, on iOS too. Bump `version` in `pubspec.yaml`,
write what is new in `metadata/android/en-US/changelogs/default.txt`, then
Actions tab → **Android build** → **Run workflow**, with this app chosen: the
[archive app's](../chassidus_archive/README.md#releasing-to-google-play) way.
It doesn't send the store text or pictures.

### From a computer

A computer that has the upload key can build a release and send it with the
[gplay](https://github.com/tamtom/play-console-cli) command line tool.

The key is `upload.jks` with its password in `upload-password.txt`, both in
`~/.emunas-android/`, and `android/key.properties` (git-ignored) points the
build to it. Back the folder up somewhere private. Google holds the key that
signs what people install, so a lost upload key can be reset in Play Console.

With a build number above the last one Google Play has (the workflow's start
at 200000):

```sh
flutter build appbundle --release --build-number=<number>
gplay preflight --file build/app/outputs/bundle/release/app-release.aab
gplay release --package com.emunas.app --track internal --status draft \
  --bundle build/app/outputs/bundle/release/app-release.aab \
  --release-notes "$(cat metadata/android/en-US/changelogs/default.txt)"
```

A draft waits in Play Console until someone rolls it out. Adding
`--listings-dir metadata/android` also replaces the store text. The icon and
feature graphic (drawn from `store/feature-graphic.svg`) and the screenshots
are in `metadata/android/en-US/images/`. The answers to Play Console's forms
are in [store/play-answers.md](store/play-answers.md).

## Releasing to the App Store

Actions tab → **iOS build** → **Run workflow**, with this app chosen: the
[archive app's](../chassidus_archive/README.md#releasing-to-the-app-store) way,
with this app's listing in `metadata/ios/`, its answers in
[store/app-store-answers.md](store/app-store-answers.md), and its pictures from
the **iOS screenshots** workflow. Nothing is submitted by a workflow: press
**Add for Review** in [App Store Connect](https://appstoreconnect.apple.com/apps).
