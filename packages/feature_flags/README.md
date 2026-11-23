# feature_flags

Build-time flags for the workspace's apps, read once here: the release
channel a build was made for (`RELEASE_CHANNEL`), whether the study beta is
compiled in (`studyBetaEnabled`: every study series, not only the ones whose
teacher allowed publication) and, for a branch preview, the site its guides
come from (`studyDataBase`). The flags are constants, so code behind a
`false` flag is removed from the build entirely.

```dart
import 'package:feature_flags/feature_flags.dart';

if (studyBetaEnabled) {
  // only in closed-beta and branch-preview builds
}
```

The study beta is on only in closed-beta and branch-preview builds made by
CI (previews are unlisted, for the owner's review; production web and the
stores never have it), and in debug runs with
`flutter run --dart-define=STUDY_BETA=true`. See "Closed beta" in
[apps/shaar_hayichud/README.md](../../apps/shaar_hayichud/README.md).
