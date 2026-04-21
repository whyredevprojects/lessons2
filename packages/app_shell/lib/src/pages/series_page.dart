import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/content_providers.dart';
import '../providers/favorites_providers.dart';
import '../providers/navigation_providers.dart';
import '../providers/playback_providers.dart';
import 'package:data_models/data_models.dart';

class SeriesPage extends ConsumerWidget {
  final String seriesId;
  final List<String> breadcrumbTagIds;

  const SeriesPage({
    super.key,
    required this.seriesId,
    this.breadcrumbTagIds = const [],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seriesAsync = ref.watch(seriesProvider(seriesId));
    final lecturesAsync = ref.watch(seriesLecturesProvider(seriesId));
    final favAsync = ref.watch(
      isFavoritedProvider(UserTarget.series(seriesId)),
    );
    final playbackState = ref.watch(playbackProvider);

    // URL-supplied chain wins; otherwise derive from the series' own
    // navigationTags so pages opened via Favorites/Recents still show a trail.
    final ancestryAsync = breadcrumbTagIds.isEmpty
        ? ref.watch(primaryAncestryProvider(UserTarget.series(seriesId)))
        : null;
    final effectiveTagIds = breadcrumbTagIds.isNotEmpty
        ? breadcrumbTagIds
        : (ancestryAsync?.value ?? const <String>[]);
    final crumbsAsync = effectiveTagIds.isEmpty
        ? null
        : ref.watch(breadcrumbsProvider(effectiveTagIds));
    final ancestorCrumbs = crumbsAsync?.value;
    final resolvedCrumbs = <NavigationCrumb>[
      ...?ancestorCrumbs,
      if (seriesAsync.value != null &&
          ancestorCrumbs != null &&
          ancestorCrumbs.isNotEmpty)
        NavigationCrumb(
          title: seriesAsync.value!.title,
          target: NavigationChild.series(seriesAsync.value!),
        ),
    ];

    return AppScaffold(
      breadcrumbs: resolvedCrumbs,
      currentNavIndex: 0,
      onNavIndexChanged: (i) {
        if (i == 0) context.go('/');
        if (i == 1) context.go('/favorites');
      },
      onBreadcrumbTapped: (index) {
        if (index >= effectiveTagIds.length) return;
        final targetTagId = effectiveTagIds[index];
        final parentTagIds = effectiveTagIds.sublist(0, index);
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
      body: seriesAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data:
            (series) => lecturesAsync.when(
              loading: () => const ContentLoadingIndicator(),
              error: (e, _) => ContentErrorWidget(error: e),
              data:
                  (lectures) => SeriesScreen(
                    series: series,
                    lectures: lectures,
                    isFavorited: favAsync.value ?? false,
                    onLectureTapped: (lecture) {
                      if (effectiveTagIds.isEmpty) {
                        context.go('/lecture/${lecture.id}');
                      } else {
                        context.go(
                          '/nav/${effectiveTagIds.join("/")}/lecture/${lecture.id}',
                        );
                      }
                    },
                    onToggleFavorite: () {
                      final target = UserTarget.series(seriesId);
                      final favNotifier = ref.read(
                        favoritesProvider.notifier,
                      );
                      if (favAsync.value ?? false) {
                        favNotifier.remove(target);
                      } else {
                        favNotifier.add(target, series.title);
                      }
                    },
                  ),
            ),
      ),
    );
  }
}
