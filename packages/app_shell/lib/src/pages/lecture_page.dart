import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app_core/app_core.dart';

import '../router/library_paths.dart';
import '../router/navigation_utils.dart';
import '../widgets/download_actions.dart';
import '../widgets/main_scaffold.dart';
import 'missing_content_actions.dart';

class LecturePage extends ConsumerWidget {
  final String lectureId;

  const LecturePage({super.key, required this.lectureId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Autoplay moved on from this class: follow it, but only while this
    // page is the one on screen (not in a tab in the background, not under
    // Downloads), and in place, so Back still goes where it went before.
    ref.listen(playbackProvider, (previous, next) {
      final wasCurrentLecture = previous?.currentLecture?.id == lectureId;
      final newLectureId = next.currentLecture?.id;
      if (wasCurrentLecture &&
          newLectureId != null &&
          newLectureId != lectureId &&
          isTopPage(context)) {
        context.replace(LibraryPaths.lecture(newLectureId));
      }
    });

    final lectureAsync = ref.watch(lectureProvider(lectureId));
    final isExtraContent =
        ref
            .watch(isEffectivelyExtraProvider(UserTarget.lecture(lectureId)))
            .value ??
        false;
    final favAsync = ref.watch(
      isFavoritedProvider(UserTarget.lecture(lectureId)),
    );
    final isRecentAsync = ref.watch(
      isRecentProvider(UserTarget.lecture(lectureId)),
    );
    final isCompletedAsync = ref.watch(isLectureCompletedProvider(lectureId));
    // Only this class's playback state: another class's position ticks
    // must not rebuild the page.
    final live = ref.watch(
      playbackProvider.select(
        (s) => s.currentLecture?.id == lectureId ? s : null,
      ),
    );
    final speed = ref.watch(playbackProvider.select((s) => s.speed));
    final savedPosAsync = ref.watch(playbackPositionProvider(lectureId));
    final autoplayNext = ref.watch(autoplayNextProvider);

    final isCurrentLecture = live != null;
    final isCurrentlyPlaying = live?.isPlaying ?? false;

    final notifier = ref.read(playbackProvider.notifier);

    return PageScaffold(
      pageId: PageId.lecture,
      body: lectureAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(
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
          final downloadButton = LectureDownloadButton(
            lectureId: lectureId,
            lecture: lecture,
          );

          final Duration position;
          final Duration duration;
          final VoidCallback? onStop;
          final VoidCallback? onSkipForward;
          final VoidCallback? onSkipBackward;
          final ValueChanged<Duration>? onSeek;
          final ValueChanged<double>? onSetSpeed;

          if (live != null) {
            position = live.position;
            duration = live.duration;
            onStop = notifier.stop;
            onSkipForward = notifier.skipForward;
            onSkipBackward = notifier.skipBackward;
            onSeek = notifier.seek;
            onSetSpeed = notifier.setSpeed;
          } else {
            final saved = savedPosAsync.value;
            position = saved?.position ?? Duration.zero;
            final total = savedDisplayDuration(saved, lecture);
            final savedPositions = ref.read(savedPositionsProvider);
            duration = total;
            onStop = null;
            onSetSpeed = null;
            onSeek = (newPos) =>
                savedPositions.seek(lectureId, newPos, duration: total);
            onSkipForward = () => savedPositions.skip(
              lectureId,
              from: position,
              delta: PlaybackNotifier.skipAmount,
              total: total,
            );
            onSkipBackward = () => savedPositions.skip(
              lectureId,
              from: position,
              delta: -PlaybackNotifier.skipAmount,
              total: total,
            );
          }

          return LectureScreen(
            lecture: lecture,
            notice: isExtraContent ? const ExtraContentNotice() : null,
            isFavorited: favAsync.value,
            isPlaying: isCurrentlyPlaying,
            isLoading: live?.isLoading ?? false,
            isCurrentLecture: isCurrentLecture,
            position: position,
            duration: duration,
            speed: speed,
            onPlayPause: () {
              if (live != null) {
                live.isPlaying ? notifier.pause() : notifier.play();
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
            onToggleAutoplay: () =>
                ref.read(autoplayNextProvider.notifier).toggle(),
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
