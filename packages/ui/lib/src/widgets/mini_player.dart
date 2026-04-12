import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class MiniPlayer extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool isPlaying;
  final Duration position;
  final Duration? duration;
  final VoidCallback onPlayPause;
  final VoidCallback onTap;

  const MiniPlayer({
    super.key,
    required this.title,
    this.subtitle,
    required this.isPlaying,
    required this.position,
    this.duration,
    required this.onPlayPause,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress =
        duration != null && duration!.inMilliseconds > 0
            ? position.inMilliseconds / duration!.inMilliseconds
            : 0.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          border: Border(
            top: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(value: progress, minHeight: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                    onPressed: onPlayPause,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'MiniPlayer - playing')
Widget previewMiniPlayerPlaying() => MiniPlayer(
  title: 'In the Beginning',
  subtitle: 'Genesis Series',
  isPlaying: true,
  position: const Duration(minutes: 12),
  duration: const Duration(minutes: 45),
  onPlayPause: () {},
  onTap: () {},
);

@Preview(name: 'MiniPlayer - paused')
Widget previewMiniPlayerPaused() => MiniPlayer(
  title: 'The Flood Narrative',
  isPlaying: false,
  position: const Duration(minutes: 3),
  duration: const Duration(minutes: 38),
  onPlayPause: () {},
  onTap: () {},
);
