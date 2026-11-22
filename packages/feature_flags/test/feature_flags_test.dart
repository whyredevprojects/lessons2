import 'package:feature_flags/feature_flags.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a build with no flags is a dev build without the study guide', () {
    // `flutter test` passes no --dart-define, like any build that doesn't
    // go through tool/ci/flutter_build.sh.
    expect(releaseChannel, 'dev');
    expect(studyGuideEnabled, isFalse);
  });

  test('the marker is a distinctive ASCII string the artifact check finds', () {
    expect(studyGuideBuildMarker, matches(RegExp(r'^[A-Z-]{20,}$')));
  });
}
