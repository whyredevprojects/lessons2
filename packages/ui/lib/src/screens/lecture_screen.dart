import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui/src/utils/responsive_utils.dart';

class LectureScreen extends StatelessWidget {
  final Lecture lecture;
  final bool isFavorited;
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final VoidCallback onToggleFavorite;
  final ValueChanged<Resource> onResourceTapped;

  const LectureScreen({
    super.key,
    required this.lecture,
    this.isFavorited = false,
    this.isPlaying = false,
    required this.onPlayPause,
    required this.onToggleFavorite,
    required this.onResourceTapped,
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
                  onPlayPause: onPlayPause,
                  onToggleFavorite: onToggleFavorite,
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
            onPlayPause: onPlayPause,
            onToggleFavorite: onToggleFavorite,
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
  final bool isFavorited;
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final VoidCallback onToggleFavorite;

  const _LectureInfo({
    required this.lecture,
    required this.isFavorited,
    required this.isPlaying,
    required this.onPlayPause,
    required this.onToggleFavorite,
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
        Text(_formatDuration(lecture.durationSeconds), style: theme.textTheme.bodySmall),
        const SizedBox(height: 24),
        Row(
          children: [
            FilledButton.icon(
              onPressed: onPlayPause,
              icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
              label: Text(isPlaying ? 'Pause' : 'Play'),
            ),
            const SizedBox(width: 12),
            IconButton.outlined(
              onPressed: onToggleFavorite,
              icon: Icon(
                isFavorited ? Icons.favorite : Icons.favorite_outline,
                color: isFavorited ? theme.colorScheme.error : null,
              ),
            ),
          ],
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

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      final mins = minutes % 60;
      return '${hours}h ${mins}m';
    }
    return '$minutes min';
  }
}

class _ResourcesPanel extends StatelessWidget {
  final Lecture lecture;
  final ValueChanged<Resource> onResourceTapped;

  const _ResourcesPanel({required this.lecture, required this.onResourceTapped});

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

@Preview(name: 'LectureScreen - playing, favorited')
Widget previewLectureScreenPlayingFavorited() => LectureScreen(
  lecture: const Lecture(
    id: 'lec1',
    title: 'In the Beginning',
    subtitle: 'Creation and its meaning',
    description:
        'A deep dive into the opening chapters of Genesis and what they teach us about the nature of existence.',
    durationSeconds: 2700,
  ),
  isPlaying: true,
  isFavorited: true,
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
