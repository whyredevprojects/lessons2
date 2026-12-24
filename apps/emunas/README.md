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

The images are in `assets/icon/`. After changing them, run
`dart run icons_launcher:create`. The status bar icon
(`android/app/src/main/res/drawable/ic_stat_sefer.xml`) is drawn separately.
