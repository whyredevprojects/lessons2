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

## Releasing to Google Play

The app's ID is `com.torahlearningtools.archive`, on iOS too, and can't change
once a store has it. The steps, the tool and the shape of the upload key are
[Emunas's](../emunas/README.md#releasing-to-google-play); the key is this app's
own, so keep it in a folder of its own.

The store text and pictures are in `metadata/android/`, the feature graphic is
drawn from `store/feature-graphic.svg`, and the answers to Play Console's forms
are in [store/play-answers.md](store/play-answers.md). The privacy policy is a
page of the archive site, `/about/privacy`, in the chassidus-archive
repository.
