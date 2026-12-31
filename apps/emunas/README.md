# emunas

Flutter app for the shiurim of Harav Moshe Wolfson zt"l: the English and
Yiddish classes by parsha, zman and series, with notes on each. Everything
but the audio is kept on the device.

```sh
cd apps/emunas
flutter run
flutter test
flutter build web --release --wasm
```

## The data

The catalog and notes are not in the app. The first time it is opened it
downloads what it opens with (0.4 MB), and the notes (17 MB) while it is in
use; after that it looks for newer data each time it is opened, downloads what
differs, and opens with it the next time
([`packages/app_data`](../../packages/app_data/README.md)).

The [emunas](https://github.com/whyredevprojects/emunas) repository builds the
data and serves it at `app-data.emunas.com` (its `packages/app-data/README.md`):
what is merged to its `main` reaches everyone who has the app, with no release
of it. There is no staging copy, so previews and a web build on `localhost`
read the same. The models are the pub.dev package
[emunas_data](https://pub.dev/packages/emunas_data).

The tests read the data as it was on one day, from the pub.dev package
[emunas_snapshot](https://pub.dev/packages/emunas_snapshot), which
`pubspec.lock` pins; `flutter pub upgrade emunas_snapshot` moves them to a newer
one. It is a dev dependency, whose files Flutter leaves out of the app.

### The search

Names are searched on the device. What is typed is also sent to
`analyze.emunas.com/api/search`, the search of the emunas repository's Analyze
site, which finds the places inside the shiurim; its index follows the notes at
every deploy of that repository. There is no staging copy the app can reach.

### The Tanya

The text comes from the pub.dev package
[seforim_offline](https://pub.dev/packages/seforim_offline); the app's
pubspec lists the one book it ships, inside the app. The times at which classes read its lines
come with the downloaded data.

## Links to classes

"Share" on a class gives its page on the Library website
(`library.emunas.com`), whose ids are the app's, and a tapped link to such a
page opens the class in the app (`lib/src/emunas_links.dart`). The website says
that this app may, in `apps/quiet/public/.well-known/` of the emunas
repository: it is live before an app that has a new address.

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
