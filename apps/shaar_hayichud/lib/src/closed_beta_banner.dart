import 'package:feature_flags/feature_flags.dart';
import 'package:material_ui/material_ui.dart';

/// A "BETA" ribbon across a corner of the app ("PREVIEW" in a branch
/// preview), shown only in a build with the study guide (the app wraps
/// itself in it behind `if (studyGuideEnabled)`), so testers and the owner
/// can tell at a glance which build they are holding.
///
/// It also carries [studyGuideBuildMarker] into the build, which CI
/// (`tool/ci/verify_gate.sh`) looks for to prove a closed-beta build has the
/// study guide compiled in, and that no other build does. Like Flutter's
/// debug banner, it only paints: taps reach the app beneath it.
class ClosedBetaBanner extends StatelessWidget {
  const ClosedBetaBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Banner(
    message: releaseChannel == 'preview' ? 'PREVIEW' : 'BETA',
    location: BannerLocation.topEnd,
    child: KeyedSubtree(
      key: const ValueKey(studyGuideBuildMarker),
      child: child,
    ),
  );
}
