import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:app_core/app_core.dart';

import 'library_paths.dart';
import 'web_history.dart';

// How the library's pages are opened.
//
// The library's routes are flat siblings under '/', so `go` to one of them
// always rebuilds the tab's stack as [/, that page]. Opening a page from
// another page of the same tab (drilling down, a recent item) therefore
// *pushes* it, so Back returns to the page it was opened from. Jumps keep
// `go`: breadcrumbs, and links from other tabs or from the shell (favorites,
// goals, the mini player away from the library's tab), which switch to the
// library's tab and leave it at [/, target].

/// Opens [child] one level down, over the current page: Back returns here.
void navigateTo(BuildContext context, NavigationChild child) {
  context.push(LibraryPaths.child(child));
}

/// Opens [target] from a page in the library's own tab, over the current
/// page: Back returns here.
void navigateToTarget(BuildContext context, UserTarget target) {
  context.push(LibraryPaths.target(target));
}

/// Jumps to [target] from another tab or from the shell: switches to the
/// library's tab and leaves it at [library home, target], so Back from there
/// goes to the library's home, not to the tab the jump came from.
void jumpToTarget(BuildContext context, UserTarget target) {
  context.go(LibraryPaths.target(target));
}

/// Opens [location], a page of the library's tab, from anywhere in the shell
/// (its app bar): over the current page in the library's own tab, a jump from
/// another one, unless it is one of [over], the first locations of tabs that
/// the library's pages open over (`LibraryTab.opensLibraryPages`). Does nothing
/// when it is the page on screen.
void openInLibrary(
  BuildContext context,
  String location, {
  Iterable<String> over = const [],
}) {
  final router = GoRouter.of(context);
  final tab = _currentTabMatches(router) ?? const [];
  if (tab.lastOrNull?.matchedLocation == location) return;
  final root = tab.firstOrNull?.matchedLocation;
  root == LibraryPaths.home || over.contains(root)
      ? context.push(location)
      : context.go(location);
}

/// Opens [location], a page of the library's tab that a link from outside the
/// app is to, on whatever is showing: over the current page in the library's
/// own tab, so Back returns to it, and a jump from anywhere else.
void openFromOutside(GoRouter router, String location) {
  final matches = router.routerDelegate.currentConfiguration.matches;
  final tab = matches.lastOrNull is ShellRouteMatch
      ? _currentTabMatches(router) ?? const <RouteMatchBase>[]
      : const <RouteMatchBase>[];
  final path = Uri.decodeFull(Uri.parse(location).path);
  if (tab.isNotEmpty && Uri.decodeFull(tab.last.matchedLocation) == path) {
    // Its page is open already: the link may be to another time in it.
    router.replace<void>(location);
  } else if (tab.firstOrNull?.matchedLocation == LibraryPaths.home) {
    router.push<void>(location);
  } else {
    router.go(location);
  }
}

/// Parses the current [state] to derive a [UserTarget] if the path matches
/// one of the canonical detail routes.
UserTarget? deriveTarget(GoRouterState state) {
  final p = state.pathParameters;
  final path = state.uri.path;
  if (path.startsWith('/lecture/')) {
    final id = p['lectureId'];
    return id != null ? UserTarget.lecture(id) : null;
  }
  if (path.startsWith('/series/')) {
    final id = p['seriesId'];
    return id != null ? UserTarget.series(id) : null;
  }
  if (path.startsWith('/nav/')) {
    final id = p['tagId'];
    return id != null ? UserTarget.navigationTag(id) : null;
  }
  if (path.startsWith('/meta/')) {
    final id = p['metaId'];
    return id != null ? UserTarget.metaTag(id) : null;
  }
  return null;
}

/// Start (or resume) playback of [lecture].
void playLecture(WidgetRef ref, Lecture lecture, {String? seriesId}) {
  ref.read(playbackProvider.notifier).load(lecture, seriesId: seriesId);
}

/// Opens [lecture]'s page over the current one and starts playback in the
/// same gesture, so audio is already loading by the time the page renders.
void openAndPlayLecture(
  BuildContext context,
  WidgetRef ref,
  Lecture lecture, {
  String? seriesId,
}) {
  context.push(LibraryPaths.lecture(lecture.id));
  playLecture(ref, lecture, seriesId: seriesId);
}

/// Whether the shell's current tab shows a page it can go back from (more
/// than its root). Read from the router's configuration, which is current
/// while the shell builds, rather than from the tab's navigator, which is
/// not updated yet then. A page open over the shell (Downloads) doesn't
/// count: it is not in a tab.
bool currentTabCanPop(GoRouter router) =>
    (_currentTabMatches(router)?.length ?? 0) > 1;

/// The pages of the shell's current tab, bottom first, or null when no tab
/// is showing (a page open over the shell).
List<RouteMatchBase>? _currentTabMatches(GoRouter router) {
  ShellRouteMatch? shell;
  List<RouteMatchBase> matches =
      router.routerDelegate.currentConfiguration.matches;
  while (true) {
    final inner = matches.whereType<ShellRouteMatch>().lastOrNull;
    if (inner == null) break;
    shell = inner;
    matches = inner.matches;
  }
  return shell?.matches;
}

/// A breadcrumb tap, in the tab whose navigator is [tabNavigator]: when
/// [location] is already a page of the current tab, goes back to it, so the
/// levels above it stay and Back still goes up one level at a time;
/// otherwise (the crumb's page was never opened in this tab, e.g. after a
/// jump) a jump to it. On the web, going back goes through the browser's
/// history when it can. [otherwise] replaces that jump.
void openCrumb(
  BuildContext context,
  NavigatorState? tabNavigator,
  String location, {
  VoidCallback? otherwise,
}) {
  final router = GoRouter.of(context);
  final wanted = Uri.decodeFull(Uri.parse(location).path);
  final tab = _currentTabMatches(router) ?? const [];
  final index = tab.lastIndexWhere(
    (m) => Uri.decodeFull(m.matchedLocation) == wanted,
  );
  final pageKey = index < 0 ? null : tab[index].pageKey;
  if (pageKey != null &&
      WebBackHistory.goBack(router, tab.length - 1 - index)) {
    return;
  }
  if (pageKey != null && tabNavigator != null) {
    tabNavigator.popUntil((r) {
      final page = r.settings;
      return page is Page && page.key == pageKey;
    });
  } else {
    otherwise == null ? context.go(location) : otherwise();
  }
}

/// Opens [target] from a page in the library's own tab, going back to it when
/// its page is already in the tab (under a page opened from it) rather than
/// opening it again on top.
void returnToTarget(
  BuildContext context,
  NavigatorState? tabNavigator,
  UserTarget target,
) => openCrumb(
  context,
  tabNavigator,
  LibraryPaths.target(target),
  otherwise: () => navigateToTarget(context, target),
);

/// Whether the page built in [context] is the one on top of the router: the
/// current page of the current tab, with nothing open over the shell.
bool isTopPage(BuildContext context) {
  final router = GoRouter.maybeOf(context);
  if (router == null || router.routerDelegate.currentConfiguration.isEmpty) {
    return false;
  }
  return router.state.pageKey == GoRouterState.of(context).pageKey;
}
