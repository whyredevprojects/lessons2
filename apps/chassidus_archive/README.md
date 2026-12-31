# chassidus_archive

Flutter app for the Chassidus Shiurim Archive: every class of the archive by
speaker, sefer, parsha, date and topic, AI-made notes on thousands of them,
and the seforim themselves, with the classes on their lines and study guides
made from the notes beside them. Everything but the audio, and the
search inside the classes, is kept on the device.

```sh
cd apps/chassidus_archive
flutter run
flutter test
tool/build_web.sh          # for the web, as it is deployed
```

## The data

None of it is in the app. The first time the app is opened it downloads what
it opens with (3 MB), and the rest (34 MB) while it is in use; after that it
looks for newer data each time it is opened, downloads what differs, and opens
with it the next time ([`packages/app_data`](../../packages/app_data/README.md)).

The [chassidus-archive](https://github.com/yringler/chassidus-archive)
repository builds and serves it (its `sites/packages/app-data/README.md`), and
has the package that reads it, `chassidus_archive_data`, which `pubspec.yaml`
takes from there by commit. New data needs no release of the app.

On a device the app reads `app-data.shiurim.torahlearningtools.com`; the
staging site, web previews and a web build on `localhost` read what that
repository's `staging` branch made. The tests read all of it from `.data`:

```sh
dart run tool/fetch_data.dart            # or with --staging
```

## Links to classes

"Share" on a class gives its page on the
[archive's website](https://archive.shiurim.torahlearningtools.com), whose ids
are the app's, and a tapped link to such a page opens the class in the app
(`lib/src/archive_links.dart`). The website says that this app may, in the
files that `sites/apps/archive/src/build/app-links.ts` in the chassidus-archive
repository makes: they are live before an app that has a new address.

## On the web

The app in a browser, for computers and for phones that can't install it. The
[archive's website](https://archive.shiurim.torahlearningtools.com) stays the
one that search engines show and that opens fast; this has what the website
doesn't: goals, favorites and places in classes that sync, beside the same reader as on the phone. Not
on the web: downloads, and anything without a connection.

`.github/workflows/archive-web.yml` deploys a Cloudflare Worker (`cloudflare/`):

| Branch | Address | Servers |
|---|---|---|
| `master` | `https://app.shiurim.torahlearningtools.com` | the real ones |
| `staging` | `https://app-staging.shiurim.torahlearningtools.com` | staging (search has none, so it is the real one) |

The data has to be served first, so chassidus-archive is deployed before this;
the workflow stops if it isn't. The accounts and the shiurim API
(torahlearningtools) let only the addresses in their `APP_ORIGINS` in.

**Nothing may come from Google's hosts**, which filtered connections can
block: the engine is built in, and the letters the app has no font of come
through the Worker.

### Previews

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

The run doesn't send the store text or pictures. To send the text alone, edit
it in `metadata/android/en-US/` and run this in PowerShell, from this folder:

```powershell
$app = "com.torahlearningtools.archive"
$edit = (gplay edits create --package $app | ConvertFrom-Json).id
gplay sync import-listings --package $app --edit $edit --dir metadata/android
gplay edits validate --package $app --edit $edit
gplay edits commit --package $app --edit $edit
```

Nothing changes in the store until the last line, which sends it to Google for
review. The listing is one for everyone, so send it with the production
release it describes. `gplay sync import-images`, with the same options, adds
the pictures to the edit.

To release from a computer that has the upload key, the steps are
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
