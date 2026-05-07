import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui/src/utils/duration_utils.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';

class LectureScreen extends StatelessWidget {
  final Lecture lecture;

  /// null while the favorite state is loading (shows disabled neutral icon).
  final bool? isFavorited;
  final bool isPlaying;
  final bool isLoading;
  // Set when this lecture is the currently loaded one
  final bool isCurrentLecture;
  final Duration? position;
  final Duration duration;
  final double speed;
  final VoidCallback onPlayPause;
  final VoidCallback onToggleFavorite;
  final ValueChanged<Resource> onResourceTapped;
  final VoidCallback? onStop;
  final VoidCallback? onSkipForward;
  final VoidCallback? onSkipBackward;
  final ValueChanged<Duration>? onSeek;
  final ValueChanged<double>? onSetSpeed;
  final Widget? downloadButton;
  final bool autoplayNext;
  final VoidCallback? onToggleAutoplay;

  /// null while the completion state is loading (shows disabled icon).
  final bool? isCompleted;
  final VoidCallback? onToggleCompleted;

  const LectureScreen({
    super.key,
    required this.lecture,
    this.isFavorited,
    this.isPlaying = false,
    this.isLoading = false,
    this.isCurrentLecture = false,
    this.position,
    this.duration = Duration.zero,
    this.speed = 1.0,
    required this.onPlayPause,
    required this.onToggleFavorite,
    required this.onResourceTapped,
    this.onStop,
    this.onSkipForward,
    this.onSkipBackward,
    this.onSeek,
    this.onSetSpeed,
    this.downloadButton,
    this.autoplayNext = false,
    this.onToggleAutoplay,
    this.isCompleted,
    this.onToggleCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = screenSizeOf(context);
    final hPad = horizontalPaddingFor(screenSize);

    if (screenSize == ScreenSize.expanded && lecture.resources.isNotEmpty) {
      return ContentConstraint(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(hPad),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: _LectureInfo(
                  lecture: lecture,
                  isFavorited: isFavorited,
                  isPlaying: isPlaying,
                  isLoading: isLoading,
                  isCurrentLecture: isCurrentLecture,
                  position: position,
                  duration: duration,
                  speed: speed,
                  onPlayPause: onPlayPause,
                  onToggleFavorite: onToggleFavorite,
                  onStop: onStop,
                  onSkipForward: onSkipForward,
                  onSkipBackward: onSkipBackward,
                  onSeek: onSeek,
                  onSetSpeed: onSetSpeed,
                  downloadButton: downloadButton,
                  autoplayNext: autoplayNext,
                  onToggleAutoplay: onToggleAutoplay,
                  isCompleted: isCompleted,
                  onToggleCompleted: onToggleCompleted,
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                flex: 2,
                child: _ResourcesPanel(
                  lecture: lecture,
                  onResourceTapped: onResourceTapped,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Compact / medium — single column; also expanded with no resources
    return ContentConstraint(
      child: ListView(
        padding: EdgeInsets.all(hPad),
        children: [
          _LectureInfo(
            lecture: lecture,
            isFavorited: isFavorited,
            isPlaying: isPlaying,
            isLoading: isLoading,
            isCurrentLecture: isCurrentLecture,
            position: position,
            duration: duration,
            speed: speed,
            onPlayPause: onPlayPause,
            onToggleFavorite: onToggleFavorite,
            onStop: onStop,
            onSkipForward: onSkipForward,
            onSkipBackward: onSkipBackward,
            onSeek: onSeek,
            onSetSpeed: onSetSpeed,
            downloadButton: downloadButton,
            autoplayNext: autoplayNext,
            onToggleAutoplay: onToggleAutoplay,
            isCompleted: isCompleted,
            onToggleCompleted: onToggleCompleted,
          ),
          if (lecture.resources.isNotEmpty) ...[
            const SizedBox(height: 24),
            _ResourcesPanel(
              lecture: lecture,
              onResourceTapped: onResourceTapped,
            ),
          ],
        ],
      ),
    );
  }
}

class _LectureInfo extends StatelessWidget {
  final Lecture lecture;
  final bool? isFavorited;
  final bool isPlaying;
  final bool isLoading;
  final bool isCurrentLecture;
  final Duration? position;
  final Duration duration;
  final double speed;
  final VoidCallback onPlayPause;
  final VoidCallback onToggleFavorite;
  final VoidCallback? onStop;
  final VoidCallback? onSkipForward;
  final VoidCallback? onSkipBackward;
  final ValueChanged<Duration>? onSeek;
  final ValueChanged<double>? onSetSpeed;
  final Widget? downloadButton;
  final bool autoplayNext;
  final VoidCallback? onToggleAutoplay;
  final bool? isCompleted;
  final VoidCallback? onToggleCompleted;

  const _LectureInfo({
    required this.lecture,
    this.isFavorited,
    required this.isPlaying,
    required this.isLoading,
    required this.isCurrentLecture,
    required this.position,
    required this.duration,
    required this.speed,
    required this.onPlayPause,
    required this.onToggleFavorite,
    this.onStop,
    this.onSkipForward,
    this.onSkipBackward,
    this.onSeek,
    this.onSetSpeed,
    this.downloadButton,
    this.autoplayNext = false,
    this.onToggleAutoplay,
    this.isCompleted,
    this.onToggleCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(lecture.title, style: theme.textTheme.headlineSmall),
        if (lecture.subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            lecture.subtitle!,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          formatDuration(lecture.durationSeconds),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            FilledButton.icon(
              key: TestKeys.playPause,
              onPressed: isLoading ? null : onPlayPause,
              icon: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(isPlaying ? Icons.pause : Icons.play_arrow),
              label: Text(isPlaying ? 'Pause' : 'Play'),
            ),
            const SizedBox(width: 12),
            IconButton.outlined(
              key: TestKeys.favoriteToggle,
              onPressed: isFavorited == null ? null : onToggleFavorite,
              icon: Icon(
                (isFavorited ?? false)
                    ? Icons.favorite
                    : Icons.favorite_outline,
                color: (isFavorited ?? false) ? theme.colorScheme.error : null,
              ),
            ),
            const SizedBox(width: 12),
            IconButton.outlined(
              onPressed: isCompleted == null ? null : onToggleCompleted,
              icon: Icon(
                (isCompleted ?? false)
                    ? Icons.check_circle
                    : Icons.check_circle_outline,
                color: (isCompleted ?? false)
                    ? theme.colorScheme.primary
                    : null,
              ),
              tooltip: isCompleted == null
                  ? 'Loading completion state'
                  : (isCompleted! ? 'Mark incomplete' : 'Mark complete'),
            ),
            if (downloadButton != null) ...[
              const SizedBox(width: 12),
              downloadButton!,
            ],
          ],
        ),
        // Full player controls shown when this lecture is loaded
        const SizedBox(height: 20),
        _FullPlayerControls(
          position: position ?? Duration.zero,
          duration: duration,
          speed: speed,
          onSeek: onSeek,
          onSkipBackward: onSkipBackward,
          onSkipForward: onSkipForward,
          onStop: onStop,
          onSetSpeed: onSetSpeed,
          autoplayNext: autoplayNext,
          onToggleAutoplay: onToggleAutoplay,
        ),
        if (lecture.description != null) ...[
          const SizedBox(height: 24),
          Text('About', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Text(lecture.description!, style: theme.textTheme.bodyMedium),
        ],
      ],
    );
  }
}

class _FullPlayerControls extends StatelessWidget {
  final Duration position;
  final Duration duration;
  final double speed;
  final VoidCallback? onSkipBackward;
  final VoidCallback? onSkipForward;
  final VoidCallback? onStop;
  final ValueChanged<Duration>? onSeek;
  final ValueChanged<double>? onSetSpeed;
  final bool autoplayNext;
  final VoidCallback? onToggleAutoplay;

  const _FullPlayerControls({
    required this.position,
    required this.duration,
    required this.speed,
    this.onSkipBackward,
    this.onSkipForward,
    this.onStop,
    this.onSeek,
    this.onSetSpeed,
    this.autoplayNext = false,
    this.onToggleAutoplay,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = duration.inMilliseconds;
    final progress = total > 0 ? position.inMilliseconds / total : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Seek slider
        SliderTheme(
          data: SliderTheme.of(context).copyWith(trackHeight: 4),
          child: Slider(
            value: progress.clamp(0.0, 1.0),
            onChanged: onSeek != null && total > 0
                ? (v) => onSeek!(Duration(milliseconds: (v * total).round()))
                : null,
          ),
        ),
        // Position / duration labels
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_fmt(position), style: theme.textTheme.labelSmall),
              Text(_fmt(duration), style: theme.textTheme.labelSmall),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Transport controls
        Row(
          children: [
            IconButton(
              key: TestKeys.skipBackward,
              icon: const Icon(Icons.replay_10),
              onPressed: onSkipBackward,
              tooltip: 'Back 10s',
            ),
            IconButton(
              key: TestKeys.skipForward,
              icon: const Icon(Icons.forward_10),
              onPressed: onSkipForward,
              tooltip: 'Forward 10s',
            ),
            if (onSetSpeed != null) ...[
              const SizedBox(width: 4),
              _SpeedChip(speed: speed, onSetSpeed: onSetSpeed!),
            ] else ...[
              const SizedBox(width: 4),
              _SpeedChip(speed: speed, onSetSpeed: null),
            ],
            IconButton(
              icon: Icon(
                Icons.queue_play_next,
                color: autoplayNext
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey,
              ),
              onPressed: onToggleAutoplay,
              tooltip: autoplayNext ? 'Autoplay on' : 'Autoplay off',
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: onStop,
              icon: const Icon(Icons.stop, size: 18),
              label: const Text('Stop'),
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }
}

class _SpeedChip extends StatelessWidget {
  final double speed;
  final ValueChanged<double>? onSetSpeed;

  const _SpeedChip({required this.speed, required this.onSetSpeed});

  @override
  Widget build(BuildContext context) {
    final label = speed == speed.truncateToDouble()
        ? '${speed.toInt()}×'
        : '${speed}×';
    return PopupMenuButton<double>(
      initialValue: speed,
      onSelected: onSetSpeed,
      enabled: onSetSpeed != null,
      tooltip: 'Playback speed',
      child: Chip(label: Text(label)),
      itemBuilder: (_) => const [
        PopupMenuItem(value: 0.75, child: Text('0.75×')),
        PopupMenuItem(value: 1.0, child: Text('1×')),
        PopupMenuItem(value: 1.25, child: Text('1.25×')),
        PopupMenuItem(value: 1.5, child: Text('1.5×')),
        PopupMenuItem(value: 2.0, child: Text('2×')),
      ],
    );
  }
}

class _ResourcesPanel extends StatelessWidget {
  final Lecture lecture;
  final ValueChanged<Resource> onResourceTapped;

  const _ResourcesPanel({
    required this.lecture,
    required this.onResourceTapped,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Resources', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        ...lecture.resources.map(
          (r) => ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(r.title),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => onResourceTapped(r),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}

@Preview(name: 'LectureScreen - default')
Widget previewLectureScreenDefault() => LectureScreen(
  lecture: const Lecture(
    id: 'lec1',
    title: 'In the Beginning',
    subtitle: 'Creation and its meaning',
    description:
        'A deep dive into the opening chapters of Genesis and what they teach us about the nature of existence.',
    durationSeconds: 2700,
  ),
  onPlayPause: () {},
  onToggleFavorite: () {},
  onResourceTapped: (_) {},
);

@Preview(name: 'LectureScreen - idle')
Widget previewLectureScreenIdle() => LectureScreen(
  lecture: const Lecture(
    id: 'lec1',
    title: 'In the Beginning',
    subtitle: 'Creation and its meaning',
    description:
        'A deep dive into the opening chapters of Genesis and what they teach us about the nature of existence.',
    durationSeconds: 2700,
  ),
  isCurrentLecture: false,
  position: Duration.zero,
  onPlayPause: () {},
  onToggleFavorite: () {},
  onResourceTapped: (_) {},
);

@Preview(name: 'LectureScreen - playing with controls')
Widget previewLectureScreenPlaying() => LectureScreen(
  lecture: const Lecture(
    id: 'lec1',
    title: 'In the Beginning',
    subtitle: 'Creation and its meaning',
    description:
        'A deep dive into the opening chapters of Genesis and what they teach us about the nature of existence.',
    durationSeconds: 2700,
  ),
  isPlaying: true,
  isCurrentLecture: true,
  position: const Duration(minutes: 12),
  duration: const Duration(minutes: 45),
  speed: 1.0,
  isFavorited: true,
  onPlayPause: () {},
  onToggleFavorite: () {},
  onResourceTapped: (_) {},
  onStop: () {},
  onSkipForward: () {},
  onSkipBackward: () {},
  onSeek: (_) {},
  onSetSpeed: (_) {},
);

@Preview(name: 'LectureScreen - loading')
Widget previewLectureScreenLoading() => LectureScreen(
  lecture: const Lecture(
    id: 'lec1',
    title: 'In the Beginning',
    subtitle: 'Creation and its meaning',
    durationSeconds: 2700,
  ),
  isLoading: true,
  onPlayPause: () {},
  onToggleFavorite: () {},
  onResourceTapped: (_) {},
);

@Preview(name: 'LectureScreen - with resources')
Widget previewLectureScreenWithResources() => LectureScreen(
  lecture: const Lecture(
    id: 'lec1',
    title: 'In the Beginning',
    subtitle: 'Creation and its meaning',
    durationSeconds: 2700,
    resources: [
      Resource(id: 'r1', title: 'Source Sheet — Genesis 1-3', url: ''),
      Resource(id: 'r2', title: 'Supplementary Reading', url: ''),
    ],
  ),
  onPlayPause: () {},
  onToggleFavorite: () {},
  onResourceTapped: (_) {},
);
