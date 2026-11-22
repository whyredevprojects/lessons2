// The gate's probe: CI compiles it with each combination of the build flags
// (`dart compile exe -D...`) and checks the marker is in the executable only
// when it should be, which tests the flag's logic and that the compiler
// removes the code behind it.
import 'package:feature_flags/feature_flags.dart';

void main() {
  if (studyGuideEnabled) {
    print(studyGuideBuildMarker);
  }
  print('channel: $releaseChannel');
}
