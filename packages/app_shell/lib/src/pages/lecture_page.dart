import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/content_providers.dart';
import '../providers/favorites_providers.dart';
import '../providers/navigation_providers.dart';
import '../providers/offline_providers.dart';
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
    final playbackState = ref.watch(playbackProvider);

    // URL-supplied chain wins; otherwise derive from the lecture's own
    // navigationTags so pages opened via Favorites/Recents still show a trail.
    final ancestryAsync = breadcrumbTagIds.isEmpty
        ? ref.watch(primaryAncestryProvider(UserTarget.lecture(lectureId)))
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
      if (lectureAsync.value != null &&
          ancestorCrumbs != null &&
          ancestorCrumbs.isNotEmpty)
        NavigationCrumb(
          title: lectureAsync.value!.title,
          target: NavigationChild.lecture(lectureAsync.value!),
        ),
    ];

    final isCurrentLecture = playbackState.currentLecture?.id == lectureId;
    final isCurrentlyPlaying = isCurrentLecture && playbackState.isPlaying;

    final notifier = ref.read(playbackProvider.notifier);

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
          playbackState.currentLecture != null && !isCurrentLecture
              ? MiniPlayer(
                title: playbackState.currentLecture!.title,
                subtitle: playbackState.currentLecture!.subtitle,
                isPlaying: playbackState.isPlaying,
                position: playbackState.position,
                duration: playbackState.duration,
                speed: playbackState.speed,
                onPlayPause: () {
                  playbackState.isPlaying ? notifier.pause() : notifier.play();
                },
                onTap:
                    () => context.go(
                      '/lecture/${playbackState.currentLecture!.id}',
                    ),
                onStop: notifier.stop,
                onSkipForward: notifier.skipForward,
                onSkipBackward: notifier.skipBackward,
                onSeek: notifier.seek,
                onSetSpeed: notifier.setSpeed,
              )
              : null,
      body: lectureAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (lecture) {
          final downloadAsync = ref.watch(lectureDownloadProvider(lectureId));
          final downloadService = ref.watch(downloadServiceProvider);

          final downloadButton = downloadAsync.when(
            data: (downloaded) {
              final DownloadStatus status;
              final double progress;
              if (downloaded == null) {
                status = DownloadStatus.notDownloaded;
                progress = 0.0;
              } else if (downloaded.taskId != null) {
                status = DownloadStatus.downloading;
                progress = downloaded.progress ?? 0.0;
              } else {
                status = DownloadStatus.downloaded;
                progress = 1.0;
              }
              return DownloadButton(
                status: status,
                progress: progress,
                onDownload: () => downloadService.download(lecture),
                onCancel: () => downloadService.cancel(lecture.id),
                onDelete: () => downloadService.delete(lecture.id),
              );
            },
            loading: () => const SizedBox(width: 36, height: 36),
            error:
                (_, __) => DownloadButton(
                  status: DownloadStatus.error,
                  onDownload: () => downloadService.download(lecture),
                ),
          );

          return LectureScreen(
            lecture: lecture,
            isFavorited: favAsync.value ?? false,
            isPlaying: isCurrentlyPlaying,
            isCurrentLecture: isCurrentLecture,
            position: isCurrentLecture ? playbackState.position : null,
            duration: isCurrentLecture ? playbackState.duration : null,
            speed: playbackState.speed,
            onPlayPause: () {
              if (isCurrentLecture) {
                playbackState.isPlaying ? notifier.pause() : notifier.play();
              } else if (lecture.representations.isNotEmpty) {
                notifier.load(lecture, lecture.representations.first);
              }
            },
            onToggleFavorite: () {
              final target = UserTarget.lecture(lectureId);
              final favNotifier = ref.read(favoritesProvider.notifier);
              if (favAsync.value ?? false) {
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
            onStop: notifier.stop,
            onSkipForward: notifier.skipForward,
            onSkipBackward: notifier.skipBackward,
            onSeek: notifier.seek,
            onSetSpeed: notifier.setSpeed,
            downloadButton: downloadButton,
          );
        },
      ),
    );
  }
}
