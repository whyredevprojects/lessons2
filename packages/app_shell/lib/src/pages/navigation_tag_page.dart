import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/navigation_providers.dart';
import '../providers/playback_providers.dart';

class NavigationTagPage extends ConsumerWidget {
  final String tagId;
  final List<String> breadcrumbTagIds;

  const NavigationTagPage({
    super.key,
    required this.tagId,
    this.breadcrumbTagIds = const [],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(navigationChildrenProvider(tagId));
    final playbackState = ref.watch(playbackProvider);

    // URL-supplied chain wins; otherwise derive from this tag's parentRefs so
    // single-segment /nav/:tagId URLs still show a full breadcrumb trail.
    final ancestryAsync = breadcrumbTagIds.isEmpty
        ? ref.watch(primaryAncestryProvider(UserTarget.navigationTag(tagId)))
        : null;
    final ancestorIds = breadcrumbTagIds.isNotEmpty
        ? breadcrumbTagIds
        : (ancestryAsync?.value ?? const <String>[]);

    // Resolve breadcrumbs: all parent tags + current tag
    final allTagIds = [...ancestorIds, tagId];
    final breadcrumbsAsync = ref.watch(breadcrumbsProvider(allTagIds));

    return AppScaffold(
      breadcrumbs: breadcrumbsAsync.value ?? [],
      currentNavIndex: 0,
      onNavIndexChanged: (i) {
        if (i == 0) context.go('/');
        if (i == 1) context.go('/favorites');
      },
      onBreadcrumbTapped: (index) {
        // Navigate to the tapped breadcrumb's tag
        final targetTagId = allTagIds[index];
        final parentTagIds = allTagIds.sublist(0, index);
        if (parentTagIds.isEmpty) {
          context.go('/nav/$targetTagId');
        } else {
          context.go('/nav/${parentTagIds.join("/")}/$targetTagId');
        }
      },
      bottomBar:
          playbackState.currentLecture != null
              ? MiniPlayer(
                title: playbackState.currentLecture!.title,
                subtitle: playbackState.currentLecture!.subtitle,
                isPlaying: playbackState.isPlaying,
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
      body: childrenAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data:
            (children) => NavigationTagScreen(
              children: children,
              onChildTapped:
                  (child) => _navigateToChild(context, child, ancestorIds),
            ),
      ),
    );
  }

  void _navigateToChild(
    BuildContext context,
    NavigationChild child,
    List<String> ancestorIds,
  ) {
    final parentPath = ancestorIds.isEmpty
        ? tagId
        : '${ancestorIds.join("/")}/$tagId';

    switch (child) {
      case SubTagChild(:final tag):
        context.go('/nav/$parentPath/tag/${tag.id}');
      case LectureChild(:final lecture):
        context.go('/nav/$parentPath/lecture/${lecture.id}');
      case SeriesChild(:final series):
        context.go('/nav/$parentPath/series/${series.id}');
    }
  }
}
