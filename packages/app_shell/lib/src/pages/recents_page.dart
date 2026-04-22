import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/playback_providers.dart';
import '../providers/recents_providers.dart';

class RecentsPage extends ConsumerWidget {
  const RecentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentsAsync = ref.watch(recentsProvider);
    final playbackState = ref.watch(playbackProvider);

    return AppScaffold(
      currentNavIndex: 0,
      onNavIndexChanged: (i) {
        if (i == 0) context.go('/');
        if (i == 1) context.go('/favorites');
      },
      bottomBar:
          playbackState.currentLecture != null
              ? MiniPlayer(
                title: playbackState.currentLecture!.title,
                subtitle: playbackState.currentLecture!.subtitle,
                isPlaying: playbackState.isPlaying,
                isLoading: playbackState.isLoading,
                position: playbackState.position,
                duration: playbackState.duration,
                speed: playbackState.speed,
                onPlayPause: () {
                  final notifier = ref.read(playbackProvider.notifier);
                  playbackState.isPlaying ? notifier.pause() : notifier.play();
                },
                onTap: () => context.go(
                  '/lecture/${playbackState.currentLecture!.id}',
                ),
                onStop: ref.read(playbackProvider.notifier).stop,
                onSkipForward: ref.read(playbackProvider.notifier).skipForward,
                onSkipBackward: ref.read(playbackProvider.notifier).skipBackward,
                onSeek: ref.read(playbackProvider.notifier).seek,
                onSetSpeed: ref.read(playbackProvider.notifier).setSpeed,
              )
              : null,
      body: recentsAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data:
            (recents) => RecentsScreen(
              recents: recents,
              onItemTapped: (item) => _navigateToTarget(context, item.target),
            ),
      ),
    );
  }

  void _navigateToTarget(BuildContext context, UserTarget target) {
    switch (target) {
      case LectureUserTarget(:final id):
        context.go('/lecture/$id');
      case SeriesUserTarget(:final id):
        context.go('/series/$id');
      case NavigationTagUserTarget(:final id):
        context.go('/nav/$id');
      case MetaTagUserTarget(:final id):
        context.go('/nav/$id');
    }
  }
}
