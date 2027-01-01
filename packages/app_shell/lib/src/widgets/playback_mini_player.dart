import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart';

import 'sleep_timer.dart';

/// [MiniPlayer] bound to [playbackProvider], over a running sleep timer's
/// [SleepTimerBar]. [onTap] opens wherever the
/// shell shows the playing class.
class PlaybackMiniPlayer extends ConsumerWidget {
  const PlaybackMiniPlayer({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playbackState = ref.watch(playbackProvider);
    final playbackNotifier = ref.read(playbackProvider.notifier);
    final lecture = playbackState.currentLecture;
    if (lecture == null) return const SizedBox.shrink();
    if (playbackState.part case final playing?) {
      return _partPlayer(context, playbackState, playing, playbackNotifier);
    }
    final topics = ref.watch(lectureTopicsProvider(lecture.id)).value;
    final topicIndex = topics?.indexAt(playbackState.position);
    final player = MiniPlayer(
      currentTopic: topicIndex == null
          ? null
          : topics!.topics[topicIndex].title,
      onShowTopics: topics == null
          ? null
          : () => _showTopics(context, lecture.id),
      key: TestKeys.miniPlayer,
      title: lecture.title,
      subtitle: lecture.subtitle,
      isPlaying: playbackState.isPlaying,
      isLoading: playbackState.isLoading,
      position: playbackState.position,
      duration: playbackState.duration,
      speed: playbackState.speed,
      onPlayPause: () => playbackState.isPlaying
          ? playbackNotifier.pause()
          : playbackNotifier.play(),
      onTap: onTap,
      onStop: playbackNotifier.stop,
      onSkipForward: playbackNotifier.skipForward,
      onSkipBackward: playbackNotifier.skipBackward,
      onSeek: playbackNotifier.seek,
      onSetSpeed: playbackNotifier.setSpeed,
      onSleepTimer: () => showSleepTimer(context),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [player, const SleepTimerBar()],
    );
  }

  /// One part of a class among others: the bar is as long as the part.
  Widget _partPlayer(
    BuildContext context,
    PlaybackState state,
    PlayingPart playing,
    PlaybackNotifier notifier,
  ) {
    final PlayingPart(:part, :list, :index) = playing;
    final into = state.position - part.start;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MiniPlayer(
          key: TestKeys.miniPlayer,
          title: directed(part.title),
          subtitle: joinIsolated([
            list.title,
            part.whole
                ? context.l10n.playlistPlace(index + 1, list.parts.length)
                : context.l10n.playlistPartOf(index + 1, list.parts.length),
            ?part.lecture.subtitle,
          ]),
          isPlaying: state.isPlaying,
          isLoading: state.isLoading,
          position: into < Duration.zero ? Duration.zero : into,
          duration: part.whole ? state.duration : part.length,
          speed: state.speed,
          onPlayPause: () =>
              state.isPlaying ? notifier.pause() : notifier.play(),
          onTap: list.location == null
              ? onTap
              : () => GoRouter.of(context).go(list.location!),
          onStop: notifier.stop,
          onPreviousPart: notifier.previousPart,
          onNextPart: playing.isLast ? null : notifier.nextPart,
          onKeepListening: part.whole ? null : notifier.keepListening,
          onSeek: (to) => notifier.seek(part.start + to),
          onSetSpeed: notifier.setSpeed,
          onSleepTimer: () => showSleepTimer(context),
        ),
        const SleepTimerBar(),
      ],
    );
  }

  Future<void> _showTopics(BuildContext context, String lectureId) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: _TopicsSheet(lectureId: lectureId),
      ),
    );
  }
}

/// The playing class's topics, following playback; closes (once) when
/// another class starts or playback stops.
class _TopicsSheet extends ConsumerStatefulWidget {
  const _TopicsSheet({required this.lectureId});

  final String lectureId;

  @override
  ConsumerState<_TopicsSheet> createState() => _TopicsSheetState();
}

class _TopicsSheetState extends ConsumerState<_TopicsSheet> {
  bool _closing = false;

  void _close() {
    if (_closing) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      // Only pop this sheet, and only while it is the top route.
      if (route != null && route.isCurrent) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final playing = ref.watch(
      playbackProvider.select((s) => s.currentLecture?.id),
    );
    final async = ref.watch(lectureTopicsProvider(widget.lectureId));
    final topics = async.value;
    if (playing != widget.lectureId || (async.hasValue && topics == null)) {
      _close();
      return const SizedBox.shrink();
    }
    if (topics == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final index = ref.watch(
      playbackProvider.select((s) => topics.indexAt(s.position)),
    );
    return TopicList(
      key: TestKeys.topicsSheet,
      topics: topics,
      currentIndex: index,
      onSelect: (start) => ref.read(playbackProvider.notifier).playFrom(start),
    );
  }
}
