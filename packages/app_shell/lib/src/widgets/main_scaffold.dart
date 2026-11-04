import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';
import 'package:app_core/app_core.dart';

import '../router/navigation_utils.dart';
import 'download_actions.dart';
import 'nav_destination.dart';
import 'playback_mini_player.dart';
import 'start_screen_dialog.dart';

export 'nav_destination.dart' show NavDestination;

/// The shell wrapper built by [StatefulShellRoute].
class AppShellWrapper extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;
  final GoRouterState state;

  const AppShellWrapper({
    super.key,
    required this.navigationShell,
    required this.state,
  });

  @override
  ConsumerState<AppShellWrapper> createState() => _AppShellWrapperState();
}

class _AppShellWrapperState extends ConsumerState<AppShellWrapper> {
  Future<void> _onNavLongPress(BuildContext context, int index) async {
    final destination = NavDestination.fromIndex(index) ?? NavDestination.home;
    if (await confirmStartScreen(context, destination.displayName)) {
      await ref
          .read(appSettingsProvider.notifier)
          .setStartDestination(destination.name);
    }
  }

  static final _navTabs = List<NavTab>.unmodifiable([
    for (final d in NavDestination.values)
      NavTab(
        icon: d.icon,
        selectedIcon: d.selectedIcon,
        label: d.displayName,
        destinationKey: d.testKey,
      ),
  ]);

  @override
  Widget build(BuildContext context) {
    final currentLecture = ref.watch(
      playbackProvider.select((s) => s.currentLecture),
    );

    final target = deriveTarget(widget.state);
    final breadcrumbsAsync =
        target != null ? ref.watch(breadcrumbsProvider(target)) : null;
    final breadcrumbs = breadcrumbsAsync?.value ?? const [];

    // Mini-player suppression: hide if we are viewing the currently playing lecture.
    final suppressMiniPlayer =
        target is LectureUserTarget && target.id == currentLecture?.id;

    final showMiniPlayer = !suppressMiniPlayer && currentLecture != null;

    return PlaybackSessionHost(
      child: AppScaffold(
        breadcrumbs: breadcrumbs,
        tabs: _navTabs,
        currentNavIndex: widget.navigationShell.currentIndex,
        onNavIndexChanged:
            (i) => widget.navigationShell.goBranch(
              i,
              initialLocation: i == widget.navigationShell.currentIndex,
            ),
        onNavLongPress: (i) => _onNavLongPress(context, i),
        onBreadcrumbTapped: (index) {
          if (index < breadcrumbs.length) {
            navigateTo(context, breadcrumbs[index].target);
          }
        },
        appBarActions: const [DownloadsAction()],
        bottomBar:
            showMiniPlayer
                ? PlaybackMiniPlayer(
                  onTap:
                      () => navigateToTarget(
                        context,
                        UserTarget.lecture(currentLecture.id),
                      ),
                )
                : null,
        body: widget.navigationShell,
      ),
    );
  }
}

/// The basic wrapper for page content, providing consistent background and
/// test-friendly keys.
class PageScaffold extends StatelessWidget {
  final PageId pageId;
  final Widget body;

  const PageScaffold({super.key, required this.pageId, required this.body});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: KeyedSubtree(key: TestKeys.page(pageId.name), child: body),
    );
  }
}

/// Identity for each top-level page. Used as a widget key (so tests can find
/// the active page unambiguously) and to derive the bottom nav selection.
enum PageId {
  home(NavDestination.home, isTabRoot: true),
  progress(NavDestination.progress, isTabRoot: true),
  favorites(NavDestination.favorites, isTabRoot: true),
  recents(NavDestination.home, isTabRoot: false),
  navigation(NavDestination.home, isTabRoot: false),
  metaTag(NavDestination.home, isTabRoot: false),
  lecture(NavDestination.home, isTabRoot: false),
  series(NavDestination.home, isTabRoot: false),
  downloads(NavDestination.home, isTabRoot: false),
  autoDownloads(NavDestination.home, isTabRoot: false);

  const PageId(this.destination, {required this.isTabRoot});
  final NavDestination destination;
  final bool isTabRoot;
  int get navIndex => destination.navIndex;
}
