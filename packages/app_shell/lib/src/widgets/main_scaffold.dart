import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/app_settings_provider.dart';
import '../providers/navigation_providers.dart';
import '../providers/playback_providers.dart';
import '../router/navigation_utils.dart';
import 'nav_destination.dart';

export 'nav_destination.dart' show NavDestination;

final _branchObservers = <int, RouteObserver<ModalRoute<void>>>{};

/// Returns a branch-specific RouteObserver for the given nav branch index.
/// Each StatefulShellBranch Navigator must have its own observer instance;
/// sharing one across multiple Navigators triggers an assertion failure.
RouteObserver<ModalRoute<void>> getBranchObserver(int navIndex) =>
    _branchObservers.putIfAbsent(navIndex, RouteObserver<ModalRoute<void>>.new);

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
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Set start screen'),
            content: Text(
              'Open the app to ${destination.displayName} by default?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Set'),
              ),
            ],
          ),
    );
    if (confirmed == true) {
      await ref
          .read(appSettingsProvider.notifier)
          .setStartDestination(destination);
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
    final playbackState = ref.watch(playbackProvider);
    final playbackNotifier = ref.read(playbackProvider.notifier);

    final target = deriveTarget(widget.state);
    final breadcrumbsAsync =
        target != null ? ref.watch(breadcrumbsProvider(target)) : null;
    final breadcrumbs = breadcrumbsAsync?.value ?? const [];

    final path = widget.state.uri.path;

    // Mini-player suppression: hide if we are viewing the currently playing lecture.
    final suppressMiniPlayer =
        target is LectureUserTarget &&
        target.id == playbackState.currentLecture?.id;

    final showMiniPlayer =
        !suppressMiniPlayer && playbackState.currentLecture != null;

    // Derive AppBar actions based on path
    final List<Widget>? appBarActions;
    if (path == '/' || path == '/home') {
      appBarActions = [
        if (!kIsWeb)
          IconButton(
            key: TestKeys.downloadsAction,
            icon: const Icon(Icons.download_outlined),
            tooltip: 'Downloads',
            onPressed: () => context.go('/settings/downloads'),
          ),
      ];
    } else if (path == '/settings/downloads') {
      appBarActions = [
        IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Close',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ];
    } else {
      appBarActions = null;
    }

    return AppScaffold(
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
      appBarActions: appBarActions,
      bottomBar:
          showMiniPlayer
              ? MiniPlayer(
                key: TestKeys.miniPlayer,
                title: playbackState.currentLecture!.title,
                subtitle: playbackState.currentLecture!.subtitle,
                isPlaying: playbackState.isPlaying,
                isLoading: playbackState.isLoading,
                position: playbackState.position,
                duration: playbackState.duration,
                speed: playbackState.speed,
                onPlayPause:
                    () =>
                        playbackState.isPlaying
                            ? playbackNotifier.pause()
                            : playbackNotifier.play(),
                onTap:
                    () => navigateToTarget(
                      context,
                      UserTarget.lecture(playbackState.currentLecture!.id),
                    ),
                onStop: playbackNotifier.stop,
                onSkipForward: playbackNotifier.skipForward,
                onSkipBackward: playbackNotifier.skipBackward,
                onSeek: playbackNotifier.seek,
                onSetSpeed: playbackNotifier.setSpeed,
              )
              : null,
      body: widget.navigationShell,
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
  downloads(NavDestination.home, isTabRoot: false);

  const PageId(this.destination, {required this.isTabRoot});
  final NavDestination destination;
  final bool isTabRoot;
  int get navIndex => destination.navIndex;
}
