import 'package:feature_flags/feature_flags.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud/src/closed_beta_banner.dart';

void main() {
  test('a test build is not the closed beta', () {
    // `flutter test` passes no --dart-define, so the app shows no banner.
    expect(studyGuideEnabled, isFalse);
  });

  testWidgets('the banner marks the build and lets taps through', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: ClosedBetaBanner(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    expect(find.byType(Banner), findsOneWidget);
    expect(find.byKey(const ValueKey(studyGuideBuildMarker)), findsOneWidget);
    // The corner the ribbon crosses (top-end, the top-left in RTL).
    await tester.tapAt(const Offset(20, 20));
    expect(taps, 1);
  });
}
