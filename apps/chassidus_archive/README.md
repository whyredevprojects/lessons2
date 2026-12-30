# chassidus_archive

Flutter app for the Chassidus Shiurim Archive: every class of the archive by
speaker, sefer, parsha, date and topic, AI-made notes on thousands of them,
and the seforim themselves, with the classes on their lines and study guides
made from the notes beside them. Everything but the audio, and the
search inside the classes, is in the app.

```sh
cd apps/chassidus_archive
flutter run
flutter test
flutter build web --release --wasm
```

## The data

It comes from the
[chassidus-archive](https://github.com/yringler/chassidus-archive) repository
as two packages: `chassidus_archive_data`, the models, and
`chassidus_archive_snapshot`, the files. `pubspec.lock` pins the snapshot a
build ships; to ship newer data, run
`flutter pub upgrade chassidus_archive_snapshot` and release.

To try data that isn't published, build it (that repository's
`dart/README.md`) and point a git-ignored `pubspec_overrides.yaml` at this
workspace's root to it:

```yaml
dependency_overrides:
  chassidus_archive_data:
    path: /path/to/chassidus-archive/dart/chassidus_archive_data
  chassidus_archive_snapshot:
    path: /path/to/chassidus-archive/dart/chassidus_archive_snapshot
```

`pub get` then writes those paths into `pubspec.lock`; don't commit them.

## Web preview

A pull request that touches this app or a package gets a preview at
`https://archive-pr-<number>.lessons2.pages.dev`
(`.github/workflows/archive-preview.yml`).

## Icon

The images are in `assets/icon/`. After changing them, run
`dart run icons_launcher:create`. The status bar icon
(`android/app/src/main/res/drawable/ic_stat_sefer.xml`) is drawn separately.

## Releasing to Google Play

The app's ID is `com.torahlearningtools.archive`, on iOS too, and can't change
once a store has it. Bump `version` in `pubspec.yaml`, write what is new in
`metadata/android/en-US/changelogs/default.txt` (at most 500 characters), then
Actions tab → **Android build** → **Run workflow**, with this app chosen. With
a **track** the run publishes to it; the options, the secrets that hold this
app's upload key and Google's side are in
[Shaar HaYichud's README](../shaar_hayichud/README.md#android).

The run doesn't send the store text or pictures. For those, or to release from
a computer that has the upload key, the steps are
[Emunas's](../emunas/README.md#from-a-computer); the key is this app's own, so
keep it in a folder of its own.

The store text and pictures are in `metadata/android/`, the feature graphic is
drawn from `store/feature-graphic.svg`, and the answers to Play Console's forms
are in [store/play-answers.md](store/play-answers.md). The privacy policy is a
page of the archive site, `/about/privacy`, in the chassidus-archive
repository.

## Releasing to the App Store

Actions tab → **iOS build** → **Run workflow**, with this app chosen. The
setup is [Shaar HaYichud's](../shaar_hayichud/README.md#ios), and its fastlane
lanes run here too.

- **testflight** builds the app on GitHub's Mac and uploads it.
- **build** only checks that it builds.
- **listing** sends the text and pictures in `metadata/ios/` to the version
  being prepared. Nothing is submitted: press **Add for Review** in
  [App Store Connect](https://appstoreconnect.apple.com/apps/6852158206).

Bump `version` in `pubspec.yaml` for each release. The answers to App Store
Connect's forms are in [store/app-store-answers.md](store/app-store-answers.md).

The pictures come from Apple's simulators, on a Mac with
`tool/ios_screenshots.sh`, or from the **iOS screenshots** workflow, whose
artifacts go in `metadata/ios-screenshots/en-US/`. The run also checks that
the pages open and that a class plays on iOS.
