import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ui/ui.dart';

import '../providers/auth_providers.dart';
import '../providers/playback_providers.dart';

/// Immutable carrier of per-page shell metadata.
class PageScaffoldData {
  final PageId pageId;
  final List<NavigationCrumb> breadcrumbs;
  final void Function(int index)? onBreadcrumbTapped;
  final bool breadcrumbsIncludeCurrentPage;
  final bool suppressMiniPlayer;
  final List<Widget>? appBarActions;

  const PageScaffoldData({
    required this.pageId,
    this.breadcrumbs = const [],
    this.onBreadcrumbTapped,
    this.breadcrumbsIncludeCurrentPage = true,
    this.suppressMiniPlayer = false,
    this.appBarActions,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PageScaffoldData &&
          runtimeType == other.runtimeType &&
          pageId == other.pageId &&
          breadcrumbs == other.breadcrumbs &&
          onBreadcrumbTapped == other.onBreadcrumbTapped &&
          breadcrumbsIncludeCurrentPage ==
              other.breadcrumbsIncludeCurrentPage &&
          suppressMiniPlayer == other.suppressMiniPlayer &&
          appBarActions == other.appBarActions;

  @override
  int get hashCode =>
      pageId.hashCode ^
      breadcrumbs.hashCode ^
      onBreadcrumbTapped.hashCode ^
      breadcrumbsIncludeCurrentPage.hashCode ^
      suppressMiniPlayer.hashCode ^
      appBarActions.hashCode;
}

/// Inherited widget that exposes the active [PageScaffoldData] notifier.
class PageScaffoldHost extends InheritedWidget {
  final ValueNotifier<PageScaffoldData> notifier;

  const PageScaffoldHost({
    super.key,
    required this.notifier,
    required super.child,
  });

  static PageScaffoldHost of(BuildContext context) {
    final result =
        context.dependOnInheritedWidgetOfExactType<PageScaffoldHost>();
    assert(result != null, 'No PageScaffoldHost found in context');
    return result!;
  }

  void update(PageScaffoldData data) {
    if (notifier.value != data) {
      // Defer update to avoid "setState during build" errors
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifier.value = data;
      });
    }
  }

  @override
  bool updateShouldNotify(PageScaffoldHost oldWidget) =>
      notifier != oldWidget.notifier;
}

/// The shell wrapper built by [StatefulShellRoute].
class AppShellWrapper extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;

  const AppShellWrapper({super.key, required this.navigationShell});

  @override
  ConsumerState<AppShellWrapper> createState() => _AppShellWrapperState();
}

class _AppShellWrapperState extends ConsumerState<AppShellWrapper> {
  final _activePage = ValueNotifier<PageScaffoldData>(
    const PageScaffoldData(pageId: PageId.home),
  );

  @override
  void dispose() {
    _activePage.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playbackState = ref.watch(playbackProvider);
    final notifier = ref.read(playbackProvider.notifier);
    final user = ref.watch(currentUserProvider);

    return ValueListenableBuilder<PageScaffoldData>(
      valueListenable: _activePage,
      builder: (context, data, _) {
        final showMiniPlayer =
            !data.suppressMiniPlayer && playbackState.currentLecture != null;

        final screenSize = screenSizeOf(context);
        final isCompact = screenSize == ScreenSize.compact;

        // Drawer content for compact layout
        final drawerContent = AppDrawer(
          isAuthenticated: user != null,
          userEmail: user?.email,
          onLoginTapped: () => context.push('/login'),
          onLogoutTapped: () {
            try {
              Supabase.instance.client.auth.signOut();
            } catch (_) {}
          },
          onDownloadSettingsTapped: () => context.push('/settings/downloads'),
        );

        // Auth + settings actions for medium/expanded layout
        final authActions = isCompact
            ? null
            : <Widget>[
                if (user != null)
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.account_circle),
                    tooltip: user.email ?? 'Account',
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        enabled: false,
                        child: Text(
                          user.email ?? '',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      const PopupMenuDivider(),
                      const PopupMenuItem(
                        value: 'signout',
                        child: Text('Sign out'),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'signout') {
                        try {
                          Supabase.instance.client.auth.signOut();
                        } catch (_) {}
                      }
                    },
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.login),
                    tooltip: 'Sign in',
                    onPressed: () => context.push('/login'),
                  ),
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: 'Download Settings',
                  onPressed: () => context.push('/settings/downloads'),
                ),
              ];

        final mergedActions = [
          ...?authActions,
          ...?data.appBarActions,
        ];

        return AppScaffold(
          breadcrumbs: data.breadcrumbs,
          breadcrumbsIncludeCurrentPage: data.breadcrumbsIncludeCurrentPage,
          currentNavIndex: widget.navigationShell.currentIndex,
          onNavIndexChanged:
              (i) => widget.navigationShell.goBranch(
                i,
                initialLocation: i == widget.navigationShell.currentIndex,
              ),
          onBreadcrumbTapped: data.onBreadcrumbTapped,
          appBarActions: mergedActions.isEmpty ? null : mergedActions,
          drawerContent: isCompact ? drawerContent : null,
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
                                ? notifier.pause()
                                : notifier.play(),
                    onTap:
                        () => context.push(
                          '/lecture/${playbackState.currentLecture!.id}',
                        ),
                    onStop: notifier.stop,
                    onSkipForward: notifier.skipForward,
                    onSkipBackward: notifier.skipBackward,
                    onSeek: notifier.seek,
                    onSetSpeed: notifier.setSpeed,
                  )
                  : null,
          body: PageScaffoldHost(
            notifier: _activePage,
            child: widget.navigationShell,
          ),
        );
      },
    );
  }
}

/// The replacement for MainScaffold used by individual pages.
class PageScaffold extends StatefulWidget {
  final PageId pageId;
  final Widget body;
  final List<NavigationCrumb> breadcrumbs;
  final void Function(int index)? onBreadcrumbTapped;
  final bool breadcrumbsIncludeCurrentPage;
  final bool suppressMiniPlayer;
  final List<Widget>? appBarActions;

  const PageScaffold({
    super.key,
    required this.pageId,
    required this.body,
    this.breadcrumbs = const [],
    this.onBreadcrumbTapped,
    this.breadcrumbsIncludeCurrentPage = true,
    this.suppressMiniPlayer = false,
    this.appBarActions,
  });

  @override
  State<PageScaffold> createState() => _PageScaffoldState();
}

class _PageScaffoldState extends State<PageScaffold> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateHost();
  }

  @override
  void didUpdateWidget(PageScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateHost();
  }

  void _updateHost() {
    PageScaffoldHost.of(context).update(
      PageScaffoldData(
        pageId: widget.pageId,
        breadcrumbs: widget.breadcrumbs,
        onBreadcrumbTapped: widget.onBreadcrumbTapped,
        breadcrumbsIncludeCurrentPage: widget.breadcrumbsIncludeCurrentPage,
        suppressMiniPlayer: widget.suppressMiniPlayer,
        appBarActions: widget.appBarActions,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: KeyedSubtree(
        key: TestKeys.page(widget.pageId.name),
        child: widget.body,
      ),
    );
  }
}

enum NavDestination {
  home(0, '/'),
  favorites(1, '/favorites');

  const NavDestination(this.navIndex, this.route);
  final int navIndex;
  final String route;

  static NavDestination? fromIndex(int index) {
    for (final d in values) {
      if (d.navIndex == index) return d;
    }
    return null;
  }
}

/// Identity for each top-level page. Used as a widget key (so tests can find
/// the active page unambiguously) and to derive the bottom nav selection.
enum PageId {
  home(NavDestination.home, isTabRoot: true),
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
