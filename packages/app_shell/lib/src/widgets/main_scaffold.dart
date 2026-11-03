import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';
import 'package:app_core/app_core.dart';

import '../router/navigation_utils.dart';
import 'nav_destination.dart';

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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(playbackProvider.notifier).restoreLast();
    });
  }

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

    final path = widget.state.uri.path;

    // Mini-player suppression: hide if we are viewing the currently playing lecture.
    final suppressMiniPlayer =
        target is LectureUserTarget && target.id == currentLecture?.id;

    final showMiniPlayer = !suppressMiniPlayer && currentLecture != null;

    final appBarActions = lectureLibraryAppBarActions(context, path);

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
              ? PlaybackMiniPlayer(
                onTap:
                    () => navigateToTarget(
                      context,
                      UserTarget.lecture(currentLecture.id),
                    ),
              )
              : null,
      body: widget.navigationShell,
    );
  }
}

/// Asks whether the app should open on the tab [label] (long-press on a
/// tab). True when confirmed.
Future<bool> confirmStartScreen(BuildContext context, String label) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder:
        (ctx) => AlertDialog(
          title: const Text('Set start screen'),
          content: Text('Open the app to $label by default?'),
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
  return confirmed ?? false;
}

/// App bar actions of the lecture library's own pages: a Downloads button on
/// home (not on web) and Close on download settings; none elsewhere.
List<Widget>? lectureLibraryAppBarActions(BuildContext context, String path) {
  if (path == '/') {
    return [
      if (!kIsWeb)
        IconButton(
          key: TestKeys.downloadsAction,
          icon: const Icon(Icons.download_outlined),
          tooltip: 'Downloads',
          onPressed: () => context.go('/settings/downloads'),
        ),
    ];
  }
  if (path == '/settings/downloads') {
    return [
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
  }
  return null;
}

/// [MiniPlayer] bound to [playbackProvider]. [onTap] opens wherever the
/// shell shows the playing class.
class PlaybackMiniPlayer extends ConsumerWidget {
  const PlaybackMiniPlayer({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playbackState = ref.watch(playbackProvider);
    final playbackNotifier = ref.read(playbackProvider.notifier);
    final lecture = playbackState.currentLecture;
    if (lecture == null) return const SizedBox.shrink();
    final topics = ref.watch(lectureTopicsProvider(lecture.id)).value;
    final topicIndex = topics?.indexAt(playbackState.position);
    return MiniPlayer(
      currentTopic:
          topicIndex == null ? null : topics!.topics[topicIndex].title,
      onShowTopics:
          topics == null ? null : () => _showTopics(context, lecture.id),
      key: TestKeys.miniPlayer,
      title: lecture.title,
      subtitle: lecture.subtitle,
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
      onTap: onTap,
      onStop: playbackNotifier.stop,
      onSkipForward: playbackNotifier.skipForward,
      onSkipBackward: playbackNotifier.skipBackward,
      onSeek: playbackNotifier.seek,
      onSetSpeed: playbackNotifier.setSpeed,
    );
  }

  Future<void> _showTopics(BuildContext context, String lectureId) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder:
          (context) => ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.7,
            ),
            child: _TopicsSheet(lectureId: lectureId),
          ),
    );
  }
}

/// The playing class's topics, following playback; closes (once) when
/// another class starts or playback stops.
class _TopicsSheet extends ConsumerStatefulWidget {
  const _TopicsSheet({required this.lectureId});

  final String lectureId;

  @override
  ConsumerState<_TopicsSheet> createState() => _TopicsSheetState();
}

class _TopicsSheetState extends ConsumerState<_TopicsSheet> {
  bool _closing = false;

  void _close() {
    if (_closing) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      // Only pop this sheet, and only while it is the top route.
      if (route != null && route.isCurrent) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final playing = ref.watch(
      playbackProvider.select((s) => s.currentLecture?.id),
    );
    final async = ref.watch(lectureTopicsProvider(widget.lectureId));
    final topics = async.value;
    if (playing != widget.lectureId || (async.hasValue && topics == null)) {
      _close();
      return const SizedBox.shrink();
    }
    if (topics == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final index = ref.watch(
      playbackProvider.select((s) => topics.indexAt(s.position)),
    );
    return TopicList(
      key: TestKeys.topicsSheet,
      topics: topics,
      currentIndex: index,
      onSelect: (start) async {
        final player = ref.read(playbackProvider.notifier);
        await player.seek(start);
        if (!ref.read(playbackProvider).isPlaying) await player.play();
      },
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
