/// Build-time flags, read once here and nowhere else.
///
/// Flags come from `--dart-define` and are compile-time constants, so code
/// behind a `false` flag is dead and the compiler removes it from the build
/// (dart2js, dart2wasm and AOT all tree-shake it). CI
/// (`tool/ci/check_gate.sh`) fails a change that reads `STUDY_GUIDE`,
/// `RELEASE_CHANNEL` or `STUDY_DATA_BASE` anywhere else, and only
/// `tool/ci/flutter_build.sh` passes them.
library;

/// The channel this build was made for: `production`, `preview` or
/// `closed-beta` when CI built it (`tool/ci/flutter_build.sh`), `dev` for any
/// other build (`flutter run`, a local `flutter build`).
const String releaseChannel = String.fromEnvironment(
  'RELEASE_CHANNEL',
  defaultValue: 'dev',
);

/// Whether this is a release build: how Flutter defines `kReleaseMode`, read
/// here directly so the package needs no Flutter.
const bool _releaseBuild = bool.fromEnvironment('dart.vm.product');

/// Whether the build asked for the study guide.
const bool _studyGuideRequested = bool.fromEnvironment('STUDY_GUIDE');

/// Whether the study guide is compiled into this build.
///
/// The study guide may ship only to the closed beta until permission is
/// given. Asking for it (`STUDY_GUIDE=true`) turns it on only in a
/// `closed-beta` build, a `preview` build (the branch previews: unlisted
/// URLs, for the owner's review of the UI), or a debug or profile build on
/// a developer's machine (channel `dev`). Production web, the store
/// releases and any local release build leave it out, whatever was asked.
///
/// Guard every use with `if (studyGuideEnabled)` so the code is removed
/// from the builds that leave it out; never turn it into a runtime value.
const bool studyGuideEnabled =
    _studyGuideRequested &&
    (releaseChannel == 'closed-beta' ||
        releaseChannel == 'preview' ||
        (releaseChannel == 'dev' && !_releaseBuild));

/// The site the study guide's files (`/data/study-beta/`) are fetched from,
/// when it isn't the app's own: empty means the site the book's data comes
/// from (`DataUrls.siteBase`). Branch previews set it (through
/// `tool/ci/flutter_build.sh`) to a sections branch preview that publishes
/// the export before the site does; no other channel passes it.
///
/// Read it only behind [studyGuideEnabled], like the rest of the guide.
const String studyDataBase = String.fromEnvironment('STUDY_DATA_BASE');

/// A string that is in a binary only when the study guide is compiled in.
///
/// Code reached only when [studyGuideEnabled] holds uses it, and CI
/// (`tool/ci/verify_gate.sh`) searches every built artifact for it: present
/// in a closed-beta or preview build, absent from every other.
const String studyGuideBuildMarker = 'SHY-STUDY-GUIDE-CLOSED-BETA-BUILD';
