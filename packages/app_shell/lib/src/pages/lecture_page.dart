import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/content_providers.dart';
import '../providers/favorites_providers.dart';
import '../providers/navigation_providers.dart';
import '../providers/playback_providers.dart';
import 'package:data_models/data_models.dart';

class LecturePage extends ConsumerWidget {
  final String lectureId;
  final List<String> breadcrumbTagIds;

  const LecturePage({
    super.key,
    required this.lectureId,
    this.breadcrumbTagIds = const [],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lectureAsync = ref.watch(lectureProvider(lectureId));
    final favAsync = ref.watch(
      isFavoritedProvider(UserTarget.lecture(lectureId)),
    );
    final playbackState = ref.watch(playbackNotifierProvider);
    final breadcrumbsAsync =
        breadcrumbTagIds.isNotEmpty
            ? ref.watch(breadcrumbsProvider(breadcrumbTagIds))
            : null;

    final isCurrentlyPlaying =
        playbackState.currentLecture?.id == lectureId &&
        playbackState.isPlaying;

    return AppScaffold(
      breadcrumbs: breadcrumbsAsync?.valueOrNull ?? [],
      currentNavIndex: 0,
      onNavIndexChanged: (i) {
        if (i == 0) context.go('/');
        if (i == 1) context.go('/favorites');
      },
      onBreadcrumbTapped: (index) {
        if (breadcrumbTagIds.isEmpty) return;
        final targetTagId = breadcrumbTagIds[index];
        final parentTagIds = breadcrumbTagIds.sublist(0, index);
        if (parentTagIds.isEmpty) {
          context.go('/nav/$targetTagId');
        } else {
          context.go('/nav/${parentTagIds.join("/")}/$targetTagId');
        }
      },
      bottomBar:
          playbackState.currentLecture != null &&
                  playbackState.currentLecture!.id != lectureId
              ? MiniPlayer(
                title: playbackState.currentLecture!.title,
                subtitle: playbackState.currentLecture!.subtitle,
                isPlaying: playbackState.isPlaying,
                position: playbackState.position,
                duration: playbackState.duration,
                onPlayPause: () {
                  final notifier = ref.read(playbackNotifierProvider.notifier);
                  playbackState.isPlaying ? notifier.pause() : notifier.play();
                },
                onTap:
                    () => context.go(
                      '/lecture/${playbackState.currentLecture!.id}',
                    ),
              )
              : null,
      body: lectureAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data:
            (lecture) => LectureScreen(
              lecture: lecture,
              isFavorited: favAsync.valueOrNull ?? false,
              isPlaying: isCurrentlyPlaying,
              onPlayPause: () {
                final notifier = ref.read(playbackNotifierProvider.notifier);
                if (playbackState.currentLecture?.id == lectureId) {
                  playbackState.isPlaying ? notifier.pause() : notifier.play();
                } else if (lecture.representations.isNotEmpty) {
                  notifier.load(lecture, lecture.representations.first);
                }
              },
              onToggleFavorite: () {
                final target = UserTarget.lecture(lectureId);
                final favNotifier = ref.read(
                  favoritesNotifierProvider.notifier,
                );
                if (favAsync.valueOrNull ?? false) {
                  favNotifier.remove(target);
                } else {
                  favNotifier.add(target, lecture.title);
                }
              },
              onResourceTapped: (resource) async {
                final uri = Uri.tryParse(resource.url);
                if (uri != null) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
            ),
      ),
    );
  }
}
