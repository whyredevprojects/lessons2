import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';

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
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Title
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

        // Duration
        Text(
          _formatDuration(lecture.durationSeconds),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 24),

        // Play + Favorite buttons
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
        const SizedBox(height: 24),

        // Description
        if (lecture.description != null) ...[
          Text('About', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Text(lecture.description!, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 24),
        ],

        // Resources
        if (lecture.resources.isNotEmpty) ...[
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
    return '${minutes} min';
  }
}
