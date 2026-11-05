import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../router/navigation_utils.dart';
import '../router/web_history.dart';

/// Back (the system's, including Android's predictive back) at the root of
/// a tab other than the start tab goes to the start tab, as its tab bar
/// would; at the start tab's root it leaves the app as usual. Back within
/// a tab is the tab's own navigator's, and Back from a page open over the
/// shell (Downloads) closes that page: neither reaches this.
///
/// Wrap the shell's scaffold in it (inside the `StatefulShellRoute`'s
/// builder, so it belongs to the shell's route).
class TabBackScope extends StatelessWidget {
  const TabBackScope({
    super.key,
    required this.navigationShell,
    required this.startIndex,
    required this.child,
  });

  final StatefulNavigationShell navigationShell;

  /// The start tab: the one the app opens on.
  final int startIndex;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: navigationShell.currentIndex == startIndex,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) navigationShell.goBranch(startIndex);
    },
    child: child,
  );
}

/// The shell scaffold's back button (`AppScaffold.onBack`): goes back one
/// page in the current tab (on the web through the browser's history when
/// it can), or null when the tab is at its root.
VoidCallback? tabBack(BuildContext context) {
  final router = GoRouter.of(context);
  if (!currentTabCanPop(router)) return null;
  return () {
    if (!WebBackHistory.goBack(router, 1)) router.pop();
  };
}
