import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/playback_providers.dart';

/// The app-wide scaffold every page body sits inside.
///
/// Owns the bottom nav destination → route mapping, MiniPlayer wiring,
/// and current-nav-index derivation from the active route. Pages provide
/// their body and optional breadcrumbs; they do not read [playbackProvider]
/// themselves and do not know what routes the nav bar points at.
class MainScaffold extends ConsumerWidget {
  const MainScaffold({
    super.key,
    required this.pageId,
    required this.body,
    this.breadcrumbs = const [],
    this.onBreadcrumbTapped,
    this.suppressMiniPlayer = false,
    this.appBarActions,
  });

  final PageId pageId;
  final Widget body;
  final List<NavigationCrumb> breadcrumbs;
  final void Function(int index)? onBreadcrumbTapped;

  /// Set true on pages that render their own full playback controls
  /// (currently just [LecturePage] when viewing the current lecture).
  final bool suppressMiniPlayer;

  final List<Widget>? appBarActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playbackState = ref.watch(playbackProvider);
    final notifier = ref.read(playbackProvider.notifier);
    final showMiniPlayer =
        !suppressMiniPlayer && playbackState.currentLecture != null;

    return AppScaffold(
      key: ValueKey('page_${pageId.name}'),
      breadcrumbs: breadcrumbs,
      currentNavIndex: pageId.navIndex,
      onNavIndexChanged: (i) => _onNavTap(context, i),
      onBreadcrumbTapped: onBreadcrumbTapped,
      appBarActions: appBarActions,
      body: body,
      bottomBar: showMiniPlayer
          ? MiniPlayer(
              key: const Key('mini_player'),
              title: playbackState.currentLecture!.title,
              subtitle: playbackState.currentLecture!.subtitle,
              isPlaying: playbackState.isPlaying,
              isLoading: playbackState.isLoading,
              position: playbackState.position,
              duration: playbackState.duration,
              speed: playbackState.speed,
              onPlayPause: () => playbackState.isPlaying
                  ? notifier.pause()
                  : notifier.play(),
              onTap: () => context.go(
                '/lecture/${playbackState.currentLecture!.id}',
              ),
              onStop: notifier.stop,
              onSkipForward: notifier.skipForward,
              onSkipBackward: notifier.skipBackward,
              onSeek: notifier.seek,
              onSetSpeed: notifier.setSpeed,
            )
          : null,
    );
  }

  void _onNavTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/');
      case 1:
        context.go('/favorites');
    }
  }
}

/// Identity for each top-level page. Used as a widget key (so tests can find
/// the active page unambiguously) and to derive the bottom nav selection.
enum PageId {
  home(0),
  favorites(1),
  recents(0),
  navigation(0),
  lecture(0),
  series(0);

  const PageId(this.navIndex);
  final int navIndex;
}
