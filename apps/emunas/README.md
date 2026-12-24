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
[emunas](https://github.com/whyredevprojects/emunas) repository as two Dart
packages, `emunas_data` and `emunas_snapshot`. They are not on pub.dev yet,
so `pubspec.yaml` pins both to a commit there. That is enough to resolve,
analyze and test the workspace, but **the snapshot's files are not in git, so
the app needs them built before it runs**:

1. Check out the emunas repository at the pinned commit and build the data
   (its `dart/README.md`).
2. Add a git-ignored `pubspec_overrides.yaml` at this workspace's root:

   ```yaml
   dependency_overrides:
     emunas_data: { path: ../emunas/dart/emunas_data }
     emunas_snapshot: { path: ../emunas/dart/emunas_snapshot }
   ```

CI does the same for the web preview (`.github/actions/emunas-data`).

When the packages are published, replace the two `git:` dependencies with
their versions, and delete that action and its step in
`.github/workflows/emunas-preview.yml`.

### The Tanya

The text comes from [seforim_offline](https://github.com/whyredevprojects/seforim_offline),
pinned to a commit until it is on pub.dev. While that repository is private,
`dart pub get` needs git access to it.

## Web preview

A pull request that touches this app or a package gets a preview at
`https://emunas-pr-<number>.lessons2.pages.dev`
(`.github/workflows/emunas-preview.yml`).

## Icon

The images are in `assets/icon/`. After changing them, run
`dart run icons_launcher:create`. The status bar icon
(`android/app/src/main/res/drawable/ic_stat_sefer.xml`) is drawn separately.
