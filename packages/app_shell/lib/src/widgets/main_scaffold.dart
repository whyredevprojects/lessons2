import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/app_settings_provider.dart';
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

/// Immutable carrier of per-page shell metadata.
class PageScaffoldData {
  final PageId pageId;
  final List<NavigationCrumb> breadcrumbs;
  final void Function(int index)? onBreadcrumbTapped;

  /// When set, identifies the lecture this page is showing. The shell uses
  /// it to suppress the mini player when the currently-playing lecture is
  /// already on screen — checked against [PlaybackState.currentLecture] in
  /// the same build pass so the two inputs can never disagree by a frame.
  final String? viewingLectureId;
  final List<Widget>? appBarActions;

  const PageScaffoldData({
    required this.pageId,
    this.breadcrumbs = const [],
    this.onBreadcrumbTapped,
    this.viewingLectureId,
    this.appBarActions,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PageScaffoldData &&
          runtimeType == other.runtimeType &&
          pageId == other.pageId &&
          listEquals(breadcrumbs, other.breadcrumbs) &&
          onBreadcrumbTapped == other.onBreadcrumbTapped &&
          viewingLectureId == other.viewingLectureId &&
          appBarActions == other.appBarActions;

  @override
  int get hashCode =>
      pageId.hashCode ^
      Object.hashAll(breadcrumbs) ^
      onBreadcrumbTapped.hashCode ^
      viewingLectureId.hashCode ^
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
    final notifier = ref.read(playbackProvider.notifier);

    return ValueListenableBuilder<PageScaffoldData>(
      valueListenable: _activePage,
      builder: (context, data, _) {
        // Compute suppression from playback state + the page's own
        // viewingLectureId, both read in the same build pass. Going through
        // playbackProvider directly (rather than a deferred suppress boolean
        // pushed up from the page) keeps the inputs frame-consistent, so
        // the mini player can't flicker during route transitions.
        final currentLectureId = playbackState.currentLecture?.id;
        final suppress =
            data.viewingLectureId != null &&
            data.viewingLectureId == currentLectureId;
        final showMiniPlayer = !suppress && currentLectureId != null;

        return AppScaffold(
          breadcrumbs: data.breadcrumbs,
          tabs: _navTabs,
          currentNavIndex: widget.navigationShell.currentIndex,
          onNavIndexChanged:
              (i) => widget.navigationShell.goBranch(
                i,
                initialLocation: i == widget.navigationShell.currentIndex,
              ),
          onNavLongPress: (i) => _onNavLongPress(context, i),
          onBreadcrumbTapped: data.onBreadcrumbTapped,
          appBarActions: data.appBarActions,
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
                        () => navigateToTarget(
                          context,
                          UserTarget.lecture(playbackState.currentLecture!.id),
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

  /// Identifies the lecture this page is showing, if any. The shell uses
  /// it to hide the mini player when the playing lecture is already
  /// on screen.
  final String? viewingLectureId;
  final List<Widget>? appBarActions;

  const PageScaffold({
    super.key,
    required this.pageId,
    required this.body,
    this.breadcrumbs = const [],
    this.onBreadcrumbTapped,
    this.viewingLectureId,
    this.appBarActions,
  });

  @override
  State<PageScaffold> createState() => _PageScaffoldState();
}

class _PageScaffoldState extends State<PageScaffold> with RouteAware {
  ModalRoute<void>? _subscribedRoute;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is ModalRoute<void> && route != _subscribedRoute) {
      if (_subscribedRoute != null) {
        getBranchObserver(widget.pageId.navIndex).unsubscribe(this);
      }
      getBranchObserver(widget.pageId.navIndex).subscribe(this, route);
      _subscribedRoute = route;
    }
    _updateHost();
  }

  @override
  void didUpdateWidget(PageScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateHost();
  }

  @override
  void didPopNext() {
    _updateHost();
  }

  @override
  void dispose() {
    if (_subscribedRoute != null) {
      getBranchObserver(widget.pageId.navIndex).unsubscribe(this);
    }
    super.dispose();
  }

  void _updateHost() {
    PageScaffoldHost.of(context).update(
      PageScaffoldData(
        pageId: widget.pageId,
        breadcrumbs: widget.breadcrumbs,
        onBreadcrumbTapped: widget.onBreadcrumbTapped,
        viewingLectureId: widget.viewingLectureId,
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
