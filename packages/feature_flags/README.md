# feature_flags

Build-time flags for the workspace's apps, read once here: the release
channel a build was made for (`RELEASE_CHANNEL`) and whether the upcoming
study guide is compiled in (`studyGuideEnabled`). The flags are constants,
so code behind a `false` flag is removed from the build entirely.

```dart
import 'package:feature_flags/feature_flags.dart';

if (studyGuideEnabled) {
  // only in closed-beta builds
}
```

The study guide is on only in closed-beta builds made by CI, and in debug
runs with `flutter run --dart-define=STUDY_GUIDE=true`. See "Closed beta" in
[apps/shaar_hayichud/README.md](../../apps/shaar_hayichud/README.md).
