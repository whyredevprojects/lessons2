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
`pubspec.yaml` and update `release_notes.json` first. The build number is
the run number plus 59, so the first run builds 60, above the numbers
earlier (Codemagic) builds took; a re-run reuses it, so start a new run to publish again.
These are the production channel: they never contain the study guide (see
[Closed beta](#closed-beta)). The jobs live in the reusable
`.github/workflows/_android.yml` and `_ios.yml`, shared with the closed
beta's workflows.

### Android

`.github/workflows/android.yml`:

- **format**: `apk` installs straight on a phone; `appbundle` (.aab) is what
  Google Play takes; `both` builds the two.
- **track**: `none` only builds. `internal`, `beta` (open testing) or
  `production` also publishes the app bundle to that Google Play track.
  `alpha` (closed testing) is reserved for the closed beta, and this
  workflow refuses it.
- **status**: `completed` releases it on that track; `draft` leaves it for
  you to roll out in Play Console (for a staged rollout, say).

The run's page lists `shaar-hayichud-<build number>.apk` and/or `.aab` under
**Artifacts** for 14 days. A publishing run sends `release_notes.json` as
"What's new" (one `whatsnew-<language>` per entry, at most 500 characters
each, checked before uploading), then reads the track back from Google Play,
lists its releases in the run's summary, and fails if the new version code
isn't there. A production release waits on Google's review before it goes
live; until then Play Console shows it under **Publishing overview**.

#### The upload key

The keystore the app already uploads with. In the repository's Settings →
Secrets and variables → Actions, add the repository secrets
`ANDROID_KEYSTORE_BASE64` (`base64 -w0 upload-keystore.jks` on Linux,
`base64 -i upload-keystore.jks` on macOS), `ANDROID_KEYSTORE_PASSWORD` and
`ANDROID_KEY_ALIAS`. The workflow uses the one password for the store and
the key, as keytool's default PKCS12 format does; a keystore with two
different passwords needs converting first. Without the secrets, builds are
signed with a debug key, which Google Play refuses; a run that asks to
publish fails at once.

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
   user, edit it), and under **App permissions** add Shaar HaYichud with
   "Release apps to testing tracks" and "Release to production…".
3. **GitHub environment.** Settings → Environments → **New environment**
   named `google-play`, with two **variables** (neither is a credential):
   `GOOGLE_PLAY_WORKLOAD_IDENTITY_PROVIDER` (the name from step 1) and
   `GOOGLE_PLAY_SERVICE_ACCOUNT`
   (`play-publisher@PROJECT_ID.iam.gserviceaccount.com`). Add yourself as a
   **required reviewer** to approve every publish, if you like.

### iOS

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
2. **GitHub environment.** Settings → Environments → **New environment**
   named `app-store`, with the **variables** `APP_STORE_CONNECT_KEY_ID` and
   `APP_STORE_CONNECT_ISSUER_ID` and the **secret**
   `APP_STORE_CONNECT_PRIVATE_KEY` (the `.p8` file's whole text). Add
   yourself as a **required reviewer** to approve every upload, if you like.

## Closed beta

The study guide ([`packages/study_guide`](../../packages/study_guide/README.md),
registered in `bootstrap.dart` behind the flag) may ship **only** to a closed
group of beta testers until permission is given. It is compiled into a
build only when that build's release channel is `closed-beta` or `preview`
(the branch previews, on unlisted pages.dev URLs, for the owner's review of
the UI); every other build (production web, every store release) has none
of its code, because the flag is a compile-time constant and
the compiler drops what it guards. There is no switch to flip by mistake:
every other path refuses the flag or fails when it finds the feature.

### Cutting a closed beta

From master (the store environments only release from master, once
they're set up as below), Actions tab → Run workflow:

- **Android closed beta** (`.github/workflows/android-closed-beta.yml`):
  **track** `alpha` publishes the app bundle to Google Play's closed testing
  track, whose testers list is the beta group; `none` only builds (an APK
  to install by hand). The release is named `CLOSED BETA study guide <n> -
  DO NOT PROMOTE`. Version codes are the run number plus 100000: apart from
  production's, plain to see as a beta, and above production's, so a tester
  keeps the beta. Testers get production's fixes when a new beta is cut
  from master.
- **iOS closed beta** (`.github/workflows/ios-closed-beta.yml`): uploads to
  TestFlight through fastlane's `closed_beta` lane, with "What to Test"
  saying it's the closed beta. App Store Connect takes only build numbers
  above the version's last upload, so the beta's is that upload's whole
  number, a dot and the beta's run number (`66.3` after production's 66;
  production's next, 67, is above it again). Give it to **internal testers
  only** (App Store Connect users).

A closed-beta build shows a red **BETA** ribbon in a corner (a branch
preview, **PREVIEW**), so testers and you can tell it from the store app. Developers see the feature with
`flutter run --dart-define=STUDY_GUIDE=true` (a debug build).

The branch previews have the study guide, for the owner's review: their
URLs are unlisted, not secret. A preview reads `/data/study-beta/` from
the app's own site, unless the repository variable `STUDY_DATA_BASE`
points it at another (say a shaar-hayichud-sections branch preview, to
review study data not yet on master). The production app never shows it. There is no
web beta for testers: if one is wanted, deploy it to
a separate Cloudflare Pages project (say `lessons2-beta`) behind a
Cloudflare Access policy on its production and preview hostnames, from a
`web-closed-beta.yml` that runs the `build-web` action with channel
`closed-beta` and keeps its token in a `cloudflare-beta` environment only
master may use. Access on `lessons2` itself would gate every preview.

### Why nothing else can ship it

| Layer | What it enforces |
| --- | --- |
| `packages/feature_flags` | `studyGuideEnabled` needs `STUDY_GUIDE=true` **and** `RELEASE_CHANNEL=closed-beta` or `preview` (or a debug run); a local release build with only `STUDY_GUIDE=true` leaves it out. |
| `tool/ci/flutter_build.sh` | The only place CI runs `flutter build`. It sets both flags from the channel and refuses a caller's own. |
| The workflows | Production (`deploy.yml`), `android.yml` and `ios.yml` pass channel `production`; only the previews (`branch-preview.yml`) pass `preview`, which the store workflows refuse. The reusable `_android.yml` refuses the closed beta on any track but `alpha`/`none`, and anything else on `alpha`; `_ios.yml` picks the lane from the channel. |
| `tool/ci/verify_gate.sh` | After every build, before anything is uploaded, it searches the compiled code (web JS and wasm, `libapp.so` in an APK/bundle, `App.framework/App`) for the study guide's marker strings (feature_flags' marker, one in the study guide package's own plugin, and its data folder's path, so code of the package that escaped the flag is caught too): a production build with any of them fails, and a beta or preview build without all of them fails (which proves the check sees them). |
| `ci.yml` on every PR | `tool/ci/check_gate.sh` fails a direct `flutter build` or a build flag in a workflow, the `closed-beta` channel outside the beta workflows, the `preview` channel outside `branch-preview.yml`, a flag read outside `feature_flags`, a build that skips `verify_gate.sh`, or a study guide package that ships assets or is used outside this app. `tool/ci/probe_gate.sh` compiles a probe with every flag combination and checks the marker is only in the beta's and the preview's. |
| GitHub settings | `CODEOWNERS` puts the gate's files under the owner's review; the store environments release only from master (below). |

What CI can't block are clicks in the store consoles: **promoting** the
alpha release to another track in Play Console, and in App Store Connect
adding a beta build to an external or public-link TestFlight group or
choosing it for an App Store version. The release name, "What to Test",
the build numbers and the ribbon all say what the build is; also keep
production releases and App Store submissions to the owner's account in
both consoles. A beta under its own app id and bundle id (Android product
flavors and an Xcode scheme, its own listing with no production track)
would close this too; it isn't set up.

The study guide's data stays out of the public, versioned data: never in
sections' `/data/v1/` or its pub.dev packages. The beta reads it from the
site's unlisted, unversioned `/data/study-beta/` (`noindex`), which exposes
nothing the public sections repo doesn't already (the design's D10 and
Q3, `docs/study-guide-view.md`). If the guides must become secret, serve
that path from behind Cloudflare Access or compile them into the beta as
Dart constants.

### One-time setup (the owner)

- **Google Play:** Testing → Closed testing: use the default closed testing
  track (`alpha` in the API) for the beta, with the testers' list (an email
  list or Google Group). Regular releases use internal, open testing
  (`beta`) and production.
- **App Store Connect:** an internal TestFlight group with the testers (each
  must be an App Store Connect user); never give beta builds to an external
  group.
- **GitHub:** Settings → Environments → `google-play` and `app-store` →
  Deployment branches: **master** only (and `cloudflare-beta`, if a web beta
  is added). Settings → Branches → protect master: require a pull request
  with a code owner's review, and the **CI** checks (`Closed-beta gate`,
  `Analyze and test`).
- No new secrets or variables: both beta workflows use the same ones as
  production.

### When permission is given

In one PR: drop the channel condition from `studyGuideEnabled`
(`packages/feature_flags`); have `tool/ci/flutter_build.sh` set
`STUDY_GUIDE=true` for every channel and `verify_gate.sh` expect the
marker everywhere; lift the `alpha` rules in `_android.yml`; raise
`android.yml`'s `build-number-offset` above the beta's highest version code
(say 200000) so production supersedes it; then delete the
`*-closed-beta.yml` workflows and the ribbon.
