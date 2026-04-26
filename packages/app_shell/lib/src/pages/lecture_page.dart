import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui/ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/content_providers.dart';
import '../providers/favorites_providers.dart';
import '../providers/navigation_providers.dart';
import '../providers/offline_providers.dart';
import '../providers/playback_providers.dart';
import '../router/navigation_utils.dart';
import '../widgets/main_scaffold.dart';

class LecturePage extends ConsumerWidget {
  final String lectureId;
  final List<UserTarget> breadcrumbTargets;

  const LecturePage({
    super.key,
    required this.lectureId,
    this.breadcrumbTargets = const [],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lectureAsync = ref.watch(lectureProvider(lectureId));
    final favAsync = ref.watch(
      isFavoritedProvider(UserTarget.lecture(lectureId)),
    );
    final playbackState = ref.watch(playbackProvider);
    final autoPlayNextEnabled = ref.watch(autoPlayNextProvider);
    final breadcrumbsAsync =
        breadcrumbTargets.isNotEmpty
            ? ref.watch(breadcrumbsProvider(breadcrumbTargets))
            : null;

    final isCurrentLecture = playbackState.currentLecture?.id == lectureId;
    final isCurrentlyPlaying = isCurrentLecture && playbackState.isPlaying;

    final notifier = ref.read(playbackProvider.notifier);

    // When auto-advance loads a new lecture, follow it in the URL so the page
    // and back-stack stay in sync with what's playing.
    ref.listen<String?>(
      playbackProvider.select((s) => s.currentLecture?.id),
      (prev, next) {
        if (next == null || next == lectureId) return;
        if (!context.mounted) return;
        final nextBreadcrumbs =
            ref.read(playbackProvider).breadcrumbTargets;
        navigateToTargetWithBreadcrumbs(
          context,
          UserTarget.lecture(next),
          nextBreadcrumbs,
        );
      },
    );

    return MainScaffold(
      pageId: PageId.lecture,
      breadcrumbs: breadcrumbsAsync?.value ?? [],
      breadcrumbsIncludeCurrentPage: false,
      onBreadcrumbTapped: (index) {
        if (breadcrumbTargets.isEmpty) return;
        navigateToBreadcrumb(context, breadcrumbTargets, index);
      },
      suppressMiniPlayer: isCurrentLecture,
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
            isFavorited: favAsync.value,
            isPlaying: isCurrentlyPlaying,
            isLoading: isCurrentLecture && playbackState.isLoading,
            isCurrentLecture: isCurrentLecture,
            position: isCurrentLecture ? playbackState.position : null,
            duration: isCurrentLecture ? playbackState.duration : null,
            speed: playbackState.speed,
            onPlayPause: () {
              if (isCurrentLecture) {
                playbackState.isPlaying ? notifier.pause() : notifier.play();
              } else if (lecture.representations.isNotEmpty) {
                notifier.load(
                  lecture,
                  lecture.representations.first,
                  breadcrumbTargets: breadcrumbTargets,
                );
              }
            },
            onToggleFavorite: () {
              if (favAsync.isLoading) return;
              final target = UserTarget.lecture(lectureId);
              final favNotifier = ref.read(favoritesProvider.notifier);
              if (favAsync.value ?? false) {
                favNotifier.remove(target);
              } else {
                favNotifier.add(
                  target,
                  lecture.title,
                  breadcrumbs: BreadcrumbRef.fromTargets(breadcrumbTargets),
                );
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
            isAutoPlayNextEnabled: autoPlayNextEnabled,
            onToggleAutoPlayNext: () {
              ref
                  .read(autoPlayNextProvider.notifier)
                  .setValue(!autoPlayNextEnabled);
            },
          );
        },
      ),
    );
  }
}
