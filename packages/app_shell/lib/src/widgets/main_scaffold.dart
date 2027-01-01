import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';
import 'package:app_core/app_core.dart';
import 'package:l10n/l10n.dart';

import '../library_config.dart';
import '../router/library_paths.dart';
import '../router/library_tab.dart';
import '../router/navigation_utils.dart';
import 'app_menu.dart';
import 'download_actions.dart';
import 'hidden_player.dart';
import 'playback_mini_player.dart';
import 'shell_back.dart';
import 'start_screen_dialog.dart';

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
  Future<void> _onNavLongPress(BuildContext context, LibraryTab tab) async {
    if (await confirmStartScreen(context, tab.label(context.l10n))) {
      await ref
          .read(appSettingsProvider.notifier)
          .setStartDestination(tab.name);
    }
  }

  late final _tabs = ref.read(libraryTabsProvider);
  var _lastBreadcrumbs = const <NavigationCrumb>[];

  @override
  Widget build(BuildContext context) {
    final shell = widget.navigationShell;
    final config = ref.watch(libraryConfigProvider);
    final currentLecture = ref.watch(
      playbackProvider.select((s) => s.currentLecture),
    );
    final startIndex = _tabs.startIndex(
      ref.watch(appSettingsProvider.select((s) => s.startDestination)),
    );
    // The library's own tab is the first.
    final inLibrary =
        shell.currentIndex == 0 || _tabs[shell.currentIndex].opensLibraryPages;
    final slim = config.slimNavigation;

    final target = deriveTarget(widget.state);
    final breadcrumbsAsync = target != null
        ? ref.watch(breadcrumbsProvider(target))
        : null;
    // The last page's until this one's are known: without them their bar
    // would go and come back, and a list scrolled to its end would move.
    final breadcrumbs = breadcrumbsAsync == null
        ? const <NavigationCrumb>[]
        : breadcrumbsAsync.value ??
              (breadcrumbsAsync.isLoading ? _lastBreadcrumbs : const []);
    _lastBreadcrumbs = breadcrumbs;

    // Mini-player suppression: hide if we are viewing the currently playing
    // lecture, unless its own player is scrolled out of view.
    final onPlayingPage =
        target is LectureUserTarget && target.id == currentLecture?.id;
    final showPagePlayer = onPlayingPage
        ? ref.watch(hiddenPlayersProvider.select((h) => h[target.id]))
        : null;
    // The page's own player knows nothing of a part and those around it.
    final inPart = ref.watch(playbackProvider.select((s) => s.part != null));
    final suppressMiniPlayer =
        onPlayingPage && showPagePlayer == null && !inPart;

    final showMiniPlayer = !suppressMiniPlayer && currentLecture != null;

    return PlaybackSessionHost(
      child: TabBackScope(
        navigationShell: shell,
        startIndex: startIndex,
        child: AppScaffold(
          title: config.title,
          menu: AppMenu(title: config.title),
          menuBesideBack: slim,
          menuBadge: slim && ref.watch(downloadsSupportedProvider)
              ? ref.watch(activeDownloadCountProvider)
              : 0,
          breadcrumbs: breadcrumbs,
          tabs: [for (final t in _tabs) t.navTab(context.l10n)],
          currentNavIndex: shell.currentIndex,
          onNavIndexChanged: (i) {
            if (i == shell.currentIndex &&
                !currentTabCanPop(GoRouter.of(context))) {
              _tabs[i].onReselected?.call(ref);
            }
            shell.goBranch(i, initialLocation: i == shell.currentIndex);
          },
          onNavLongPress: (i) => _onNavLongPress(context, _tabs[i]),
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
          appBarActions: [
            ...config.appBarActions,
            if (!slim) const DownloadsAction(),
          ],
          bottomBar: showMiniPlayer
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PlaybackMiniPlayer(
                      // On the class's own page, back up to its player. In the
                      // library's tab (or one its pages open over), back to its page or opened over the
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
