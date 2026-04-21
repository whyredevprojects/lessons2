import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/home_providers.dart';
import '../providers/playback_providers.dart';
import '../providers/recents_providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeDataProvider);
    final recentsAsync = ref.watch(recentsProvider);
    final playbackState = ref.watch(playbackProvider);

    return AppScaffold(
      currentNavIndex: 0,
      onNavIndexChanged: (i) {
        if (i == 1) context.go('/favorites');
      },
      appBarActions: [
        if (!kIsWeb)
          IconButton(
            icon: const Icon(Icons.download_outlined),
            tooltip: 'Downloads',
            onPressed: () => context.push('/settings/downloads'),
          ),
      ],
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
                onTap:
                    () => context.go(
                      '/lecture/${playbackState.currentLecture!.id}',
                    ),
                onStop: ref.read(playbackProvider.notifier).stop,
                onSkipForward: ref.read(playbackProvider.notifier).skipForward,
                onSkipBackward:
                    ref.read(playbackProvider.notifier).skipBackward,
                onSeek: ref.read(playbackProvider.notifier).seek,
                onSetSpeed: ref.read(playbackProvider.notifier).setSpeed,
              )
              : null,
      body: homeAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (homeData) {
          final recents = recentsAsync.value ?? [];
          final cappedRecents = recents.take(5).toList();
          return HomeScreen(
            homeData: homeData,
            recentItems: cappedRecents,
            onTopLevelItemTapped: (item) {
              switch (item.target) {
                case NavigationTagTarget(:final tagId):
                  context.go('/nav/$tagId');
                case MetaTagTarget(:final tagId):
                  context.go('/nav/$tagId');
              }
            },
            onRecentItemTapped:
                (item) => _navigateToTarget(context, item.target),
            onViewAllRecents: () => context.go('/recents'),
          );
        },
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
