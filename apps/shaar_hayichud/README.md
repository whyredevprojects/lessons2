# shaar_hayichud

Flutter app for the Shaar HaYichud audio classes. It opens on the book's
text (the workspace's `text_shell`, with the book's sections laid out by
`text_sections`), keeps the class catalog (`app_shell`'s pages) as a tab, and
plays recordings from the Shaar HaYichud CDN.

Class content (series, sections, lecture titles, durations, CDN folders) is
maintained in
[shaar-hayichud-sections](https://github.com/yringler/shaar-hayichud-sections)
and published as `https://www.shaarhayichudresources.com/data/v1/catalog.json`.
The app:

- bundles a snapshot of the catalog, chapter text and alignments from the
  [`shaar_hayichud_snapshot`](https://pub.dev/packages/shaar_hayichud_snapshot)
  package, so it works on first launch and offline;
- fetches the live data in the background and uses it from the next launch
  on;
- reads it through the
  [`shaar_hayichud_data`](https://pub.dev/packages/shaar_hayichud_data)
  package.

Both packages are published from that repo; `pubspec.lock` pins the versions.
To change class content, edit `data/classes.txt` in shaar-hayichud-sections.
To ship it inside the app, cut a snapshot there (see its
`packages/snapshot/README.md`), then run
`dart pub upgrade shaar_hayichud_snapshot` here.

## Development

```sh
cd apps/shaar_hayichud
flutter run
flutter test
flutter build web --release --wasm
```

## Releasing

Store builds are GitHub Actions workflows you start by hand: Actions tab →
**Android build** or **iOS build** → **Run workflow**. Bump `version` in
`pubspec.yaml` and update `release_notes.json` first. What to answer in the
stores' forms is in [`store/`](store/play-answers.md). The build number is
the run number plus an offset: 59 on iOS (the first run builds 60, above
the numbers earlier Codemagic builds took), 200000 on Android (above every
version code the retired closed beta took, so production supersedes it on
its testers' devices). A re-run reuses it, so start a new run to publish
again. The jobs live in the reusable `.github/workflows/_android.yml` and
`_ios.yml`.

### Android

`.github/workflows/android.yml`:

- **app**: this one, the [archive](../chassidus_archive/README.md#releasing-to-google-play)
  or [Emunas](../emunas/README.md#releasing-to-google-play).
- **format**: `apk` installs straight on a phone; `appbundle` (.aab) is what
  Google Play takes; `both` builds the two.
- **track**: `none` only builds. `internal`, `alpha` (closed testing),
  `beta` (open testing) or `production` also publishes the app bundle to
  that Google Play track.
- **status**: `completed` releases it on that track; `draft` leaves it for
  you to roll out in Play Console (for a staged rollout, say).

The run's page lists `shaar-hayichud-<build number>.apk` and/or `.aab` (or
the other app's name) under **Artifacts** for 14 days. A publishing run sends
`release_notes.json` as "What's new" (one `whatsnew-<language>` per entry, at
most 500 characters each, checked before uploading; the other apps' are in
`metadata/android/<language>/changelogs/default.txt`), then reads the track back from Google Play,
lists its releases in the run's summary, and fails if the new version code
isn't there. A production release waits on Google's review before it goes
live; until then Play Console shows it under **Publishing overview**.

#### The upload key

Each app is signed with its own upload key, the one it already uploads with,
kept in three repository secrets:

| App | Secrets |
| --- | --- |
| shaar_hayichud | `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` |
| chassidus_archive | the same names after `CHASSIDUS_ARCHIVE_` |
| emunas | the same names after `EMUNAS_` |

On a computer that already builds the app for Google Play, its
`android/key.properties` has all three. From the app's folder, with
[gh](https://cli.github.com) signed in (this is the archive's prefix):

```sh
prefix=CHASSIDUS_ARCHIVE_
prop() { sed -n "s/^$1=//p" android/key.properties | tr -d '\r\n'; }
base64 < "$(prop storeFile)" | tr -d '\n' | gh secret set "${prefix}ANDROID_KEYSTORE_BASE64"
prop storePassword | gh secret set "${prefix}ANDROID_KEYSTORE_PASSWORD"
prop keyAlias | gh secret set "${prefix}ANDROID_KEY_ALIAS"
```

They can also be typed in under Settings → Secrets and variables → Actions.
The workflow uses the one password for the store and the key, as keytool's
default PKCS12 format does; a keystore with two different passwords needs
converting first. Without the secrets, builds are signed with a debug key,
which Google Play refuses; a run that asks to publish fails at once.

#### Google Play

Publishing signs in to Google with Workload Identity Federation: GitHub's
own short-lived token is traded for a service account's, so no Google
credential is stored anywhere. A Google Cloud project with the pool and
service account already set up for another repository can be reused: add a
provider for this repository and a binding for its environment.

1. **Google Cloud.** In the project, enable the **Google Play Android
   Developer API**, **IAM Service Account Credentials API**, **Security Token
   Service API** and **IAM API**. Then, in Cloud Shell, with `PROJECT_ID`
   replaced (skip the first two commands if the service account and pool
   exist):

   ```sh
   gcloud iam service-accounts create play-publisher --project=PROJECT_ID
   gcloud iam workload-identity-pools create github --project=PROJECT_ID --location=global \
     --display-name="GitHub Actions"
   gcloud iam workload-identity-pools providers create-oidc lessons2 \
     --project=PROJECT_ID --location=global --workload-identity-pool=github \
     --issuer-uri=https://token.actions.githubusercontent.com \
     --attribute-mapping="google.subject=assertion.sub,attribute.repository=assertion.repository" \
     --attribute-condition="assertion.repository == 'whyredevprojects/lessons2'"
   POOL=$(gcloud iam workload-identity-pools describe github --project=PROJECT_ID \
     --location=global --format='value(name)')
   # Only jobs in the google-play environment may act as the service account.
   gcloud iam service-accounts add-iam-policy-binding \
     play-publisher@PROJECT_ID.iam.gserviceaccount.com --project=PROJECT_ID \
     --role=roles/iam.workloadIdentityUser \
     --member="principal://iam.googleapis.com/$POOL/subject/repo:whyredevprojects/lessons2:environment:google-play"
   gcloud iam workload-identity-pools providers describe lessons2 --project=PROJECT_ID \
     --location=global --workload-identity-pool=github --format='value(name)'
   ```

   The last command prints the provider's name,
   `projects/<number>/locations/global/workloadIdentityPools/github/providers/lessons2`.

2. **Play Console permissions.** Users and permissions: invite
   `play-publisher@PROJECT_ID.iam.gserviceaccount.com` (or, if it's already a
   user, edit it), and under **App permissions** add each app the workflow
   publishes, with "Release apps to testing tracks" and "Release to production…".
3. **GitHub environment.** Settings → Environments → **New environment**
   named `google-play`, with two **variables** (neither is a credential):
   `GOOGLE_PLAY_WORKLOAD_IDENTITY_PROVIDER` (the name from step 1) and
   `GOOGLE_PLAY_SERVICE_ACCOUNT`
   (`play-publisher@PROJECT_ID.iam.gserviceaccount.com`). Add yourself as a
   **required reviewer** to approve every publish, if you like.

### iOS

The workflow takes the app to build, this one or the
[archive](../chassidus_archive/README.md#releasing-to-the-app-store), and what
to do: upload to TestFlight, only build, or send a listing (this app has none
in the repository). Both use this app's Gemfile and lanes.

`.github/workflows/ios.yml` builds an unsigned archive
(`flutter build ipa --no-codesign`) and fastlane's `testflight` lane
(`ios/fastlane/Fastfile`) exports and uploads it. Apple signs the export
with a cloud-managed distribution certificate, so no certificate or profile
is stored anywhere; the App Store Connect API key is all the run needs.
App Store Connect processes the build for up to half an hour after the run
ends; then it shows under TestFlight, and you can test it or submit it for
review there. The run uses a macOS runner, which a private repository pays
for by the minute.

To release from a Mac instead, with Xcode signed in to the team and Ruby
from `ios/.ruby-version`:

```sh
flutter build ipa --no-codesign --build-number=<higher than the last upload>
cd ios && bundle install
APP_STORE_CONNECT_KEY_ID=… APP_STORE_CONNECT_ISSUER_ID=… APP_STORE_CONNECT_KEY_PATH=path/to/key.p8 \
  bundle exec fastlane testflight
```

#### App Store Connect

1. **The API key.** Users and Access → Integrations → App Store Connect
   API → Team Keys, a key with the **Admin** role (cloud signing works only
   with an Admin key). An existing Admin key works; a new one's `.p8` is
   offered for download once. Note its key ID and, above the list, the
   issuer ID.
2. **Associated Domains**, for passkeys and the links in our emails
   (`Runner.entitlements`). In the
   Apple developer account: Certificates, Identifiers & Profiles →
   Identifiers → the app's → tick **Associated Domains** → Save, once for
   each app. The lane stops before the upload when the signed app lacks it.
3. **GitHub environment.** Settings → Environments → **New environment**
   named `app-store`, with the **variables** `APP_STORE_CONNECT_KEY_ID` and
   `APP_STORE_CONNECT_ISSUER_ID` and the **secret**
   `APP_STORE_CONNECT_PRIVATE_KEY` (the `.p8` file's whole text). Add
   yourself as a **required reviewer** to approve every upload, if you like.

## Study guide

Every build has the study guide
([`packages/study_guide`](../../packages/study_guide/README.md), registered
in `bootstrap.dart`), reading what shaar-hayichud-sections publishes at
`/data/v1/study/`, in its public edition: Rabbi Walters' and Rabbi
Markel's. Which series are there is decided in that repository, and reaches
every build without an app release.

There used to be a closed beta (its own workflows, a build flag and a CI
gate) for series not yet published, and then a hidden switch for Rabbi
Markel's guide; both are gone, since every series is published. Google Play's `alpha` track is now an ordinary closed testing
track.
