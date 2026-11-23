import 'package:feature_flags/feature_flags.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a build with no flags is a dev build without the study beta', () {
    // `flutter test` passes no --dart-define, like any build that doesn't
    // go through tool/ci/flutter_build.sh.
    expect(releaseChannel, 'dev');
    expect(studyBetaEnabled, isFalse);
  });

  test('the marker is a distinctive ASCII string the artifact check finds', () {
    expect(studyBetaBuildMarker, matches(RegExp(r'^[A-Z-]{20,}$')));
  });
}
