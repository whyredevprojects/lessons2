# chassidus_archive

Flutter app for the Chassidus Shiurim Archive: every class of the archive by
speaker, sefer, parsha, date and topic, AI-made notes on thousands of them,
and the seforim themselves, with the classes on their lines. Everything but
the audio is in the app.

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

## Before the first store release

The app's ID is `com.torahlearningtools.archive`, on iOS too. It can't change
once a store has it. The upload key, the store listing and a privacy policy
don't exist yet; `apps/emunas/README.md` shows how that app does each.
