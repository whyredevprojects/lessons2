import 'dart:math';

import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/content_providers.dart';
import '../providers/favorites_providers.dart';
import '../providers/infrastructure_providers.dart';
import '../providers/navigation_providers.dart';
import '../providers/offline_providers.dart';
import '../providers/playback_position_providers.dart';
import '../providers/playback_providers.dart';
import '../providers/progress_providers.dart';
import '../providers/recents_providers.dart';
import '../router/navigation_utils.dart';
import '../widgets/main_scaffold.dart';
import 'missing_content_actions.dart';

class LecturePage extends ConsumerWidget {
  final String lectureId;

  const LecturePage({super.key, required this.lectureId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(playbackProvider, (previous, next) {
      final wasCurrentLecture = previous?.currentLecture?.id == lectureId;
      final newLectureId = next.currentLecture?.id;
      if (wasCurrentLecture &&
          newLectureId != null &&
          newLectureId != lectureId) {
        context.go('/lecture/$newLectureId');
      }
    });

    final lectureAsync = ref.watch(lectureProvider(lectureId));
    final favAsync = ref.watch(
      isFavoritedProvider(UserTarget.lecture(lectureId)),
    );
    final isRecentAsync = ref.watch(
      isRecentProvider(UserTarget.lecture(lectureId)),
    );
    final isCompletedAsync = ref.watch(isLectureCompletedProvider(lectureId));
    final playbackState = ref.watch(playbackProvider);
    final savedPosAsync = ref.watch(playbackPositionProvider(lectureId));
    final autoplayNext = ref.watch(autoplayNextProvider);
    final breadcrumbsAsync = ref.watch(
      breadcrumbsProvider(UserTarget.lecture(lectureId)),
    );

    final isCurrentLecture = playbackState.currentLecture?.id == lectureId;
    final isCurrentlyPlaying = isCurrentLecture && playbackState.isPlaying;

    final notifier = ref.read(playbackProvider.notifier);

    return PageScaffold(
      pageId: PageId.lecture,
      breadcrumbs: breadcrumbsAsync.value ?? [],
      onBreadcrumbTapped: (index) {
        final crumbs = breadcrumbsAsync.value;
        if (crumbs == null || index >= crumbs.length) return;
        navigateTo(context, crumbs[index].target, replace: true);
      },
      suppressMiniPlayer: isCurrentLecture,
      body: lectureAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error:
            (e, _) => ContentErrorWidget(
              error: e,
              onRetry: () => ref.invalidate(lectureProvider(lectureId)),
              actions: missingContentActions(
                context: context,
                ref: ref,
                error: e,
                target: UserTarget.lecture(lectureId),
                isFavorited: favAsync.value ?? false,
                isRecent: isRecentAsync.value ?? false,
              ),
            ),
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

          final Duration position;
          final Duration duration;
          final VoidCallback? onStop;
          final VoidCallback? onSkipForward;
          final VoidCallback? onSkipBackward;
          final ValueChanged<Duration>? onSeek;
          final ValueChanged<double>? onSetSpeed;

          if (isCurrentLecture) {
            position = playbackState.position;
            duration = playbackState.duration;
            onStop = notifier.stop;
            onSkipForward = notifier.skipForward;
            onSkipBackward = notifier.skipBackward;
            onSeek = notifier.seek;
            onSetSpeed = notifier.setSpeed;
          } else {
            final saved = savedPosAsync.value;
            position = saved?.position ?? Duration.zero;
            final total =
                saved?.duration ??
                Duration(seconds: lecture.durationSeconds.round());
            duration = total;
            onStop = null;
            onSetSpeed = null;
            final userState = ref.read(userStateDataSourceProvider);

            onSeek =
                (newPos) => userState.savePlaybackPosition(
                  lectureId,
                  newPos,
                  duration: total,
                );
            onSkipForward =
                () => onSeek!(
                  Duration(
                    milliseconds: min(
                      position.inMilliseconds +
                          PlaybackNotifier.skipAmount.inMilliseconds,
                      total.inMilliseconds,
                    ),
                  ),
                );
            onSkipBackward =
                () => onSeek!(
                  Duration(
                    milliseconds: max(
                      0,
                      position.inMilliseconds -
                          PlaybackNotifier.skipAmount.inMilliseconds,
                    ),
                  ),
                );
          }

          return LectureScreen(
            lecture: lecture,
            isFavorited: favAsync.value,
            isPlaying: isCurrentlyPlaying,
            isLoading: isCurrentLecture && playbackState.isLoading,
            isCurrentLecture: isCurrentLecture,
            position: position,
            duration: duration,
            speed: playbackState.speed,
            onPlayPause: () {
              if (isCurrentLecture) {
                playbackState.isPlaying ? notifier.pause() : notifier.play();
              } else {
                playLecture(ref, lecture);
              }
            },
            onToggleFavorite: () {
              if (favAsync.isLoading) return;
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
            onStop: onStop,
            onSkipForward: onSkipForward,
            onSkipBackward: onSkipBackward,
            onSeek: onSeek,
            onSetSpeed: onSetSpeed,
            downloadButton: downloadButton,
            autoplayNext: autoplayNext,
            onToggleAutoplay:
                () => ref.read(autoplayNextProvider.notifier).toggle(),
            isCompleted: isCompletedAsync.value,
            onToggleCompleted: () {
              final userState = ref.read(userStateDataSourceProvider);
              if (isCompletedAsync.value ?? false) {
                userState.markUncompleted(lectureId);
              } else {
                final durationSec = lecture.durationSeconds.round();
                userState.markCompleted(
                  lectureId,
                  durationSeconds: durationSec,
                );
              }
            },
          );
        },
      ),
    );
  }
}
