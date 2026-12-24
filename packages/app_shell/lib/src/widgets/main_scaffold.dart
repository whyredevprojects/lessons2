import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';
import 'package:app_core/app_core.dart';

import '../library_config.dart';
import '../router/library_paths.dart';
import '../router/navigation_utils.dart';
import 'app_menu.dart';
import 'download_actions.dart';
import 'hidden_player.dart';
import 'nav_destination.dart';
import 'playback_mini_player.dart';
import 'shell_back.dart';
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
    final shell = widget.navigationShell;
    assert(
      shell.route.branches.length == NavDestination.values.length,
      'One branch per NavDestination, in its order',
    );
    final config = ref.watch(libraryConfigProvider);
    final currentLecture = ref.watch(
      playbackProvider.select((s) => s.currentLecture),
    );
    final startIndex = NavDestination.byName(
      ref.watch(appSettingsProvider.select((s) => s.startDestination)),
    ).navIndex;
    final inLibrary = shell.currentIndex == NavDestination.home.navIndex;

    final target = deriveTarget(widget.state);
    final breadcrumbsAsync = target != null
        ? ref.watch(breadcrumbsProvider(target))
        : null;
    final breadcrumbs = breadcrumbsAsync?.value ?? const [];

    // Mini-player suppression: hide if we are viewing the currently playing
    // lecture, unless its own player is scrolled out of view.
    final onPlayingPage =
        target is LectureUserTarget && target.id == currentLecture?.id;
    final showPagePlayer = onPlayingPage
        ? ref.watch(hiddenPlayersProvider.select((h) => h[target.id]))
        : null;
    final suppressMiniPlayer = onPlayingPage && showPagePlayer == null;

    final showMiniPlayer = !suppressMiniPlayer && currentLecture != null;

    return PlaybackSessionHost(
      child: TabBackScope(
        navigationShell: shell,
        startIndex: startIndex,
        child: AppScaffold(
          title: config.title,
          menu: config.showMenu ? const AppMenu() : null,
          breadcrumbs: breadcrumbs,
          tabs: _navTabs,
          currentNavIndex: shell.currentIndex,
          onNavIndexChanged: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          onNavLongPress: (i) => _onNavLongPress(context, i),
          onBack: tabBack(context),
          // Back to the crumb's page when the tab has it, else a jump to it.
          onBreadcrumbTapped: (index) {
            if (index < breadcrumbs.length) {
              openCrumb(
                context,
                shell
                    .route
                    .branches[shell.currentIndex]
                    .navigatorKey
                    .currentState,
                LibraryPaths.child(breadcrumbs[index].target),
              );
            }
          },
          appBarActions: const [DownloadsAction()],
          bottomBar: showMiniPlayer
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PlaybackMiniPlayer(
                      // On the class's own page, back up to its player. In the
                      // library's tab, back to its page or opened over the
                      // current one; from another tab, a jump to the library's
                      // tab.
                      onTap: () {
                        if (showPagePlayer != null) return showPagePlayer();
                        final playing = UserTarget.lecture(currentLecture.id);
                        inLibrary
                            ? returnToTarget(
                                context,
                                shell
                                    .route
                                    .branches[shell.currentIndex]
                                    .navigatorKey
                                    .currentState,
                                playing,
                              )
                            : jumpToTarget(context, playing);
                      },
                    ),
                    ?config.underMiniPlayer?.call(context),
                  ],
                )
              : null,
          body: shell,
        ),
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
/// the active page unambiguously).
enum PageId {
  home,
  progress,
  favorites,
  recents,
  navigation,
  metaTag,
  lecture,
  series,
  downloads,
  autoDownloads,
  settings,
}
