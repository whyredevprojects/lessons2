import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

import '../test_keys.dart';

class MiniPlayer extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration? duration;
  final double speed;
  final VoidCallback onPlayPause;
  final VoidCallback onTap;
  final VoidCallback? onStop;
  final VoidCallback? onSkipForward;
  final VoidCallback? onSkipBackward;
  final ValueChanged<Duration>? onSeek;
  final ValueChanged<double>? onSetSpeed;

  /// The topic under way, shown under the title ("Now: …"), when the class
  /// has topics.
  final String? currentTopic;

  /// Opens the class's topic list; the button shows only when given.
  final VoidCallback? onShowTopics;

  const MiniPlayer({
    super.key,
    required this.title,
    this.subtitle,
    required this.isPlaying,
    this.isLoading = false,
    required this.position,
    this.duration,
    this.speed = 1.0,
    required this.onPlayPause,
    required this.onTap,
    this.onStop,
    this.onSkipForward,
    this.onSkipBackward,
    this.onSeek,
    this.onSetSpeed,
    this.currentTopic,
    this.onShowTopics,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = duration?.inMilliseconds ?? 0;
    final progress = total > 0 ? position.inMilliseconds / total : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Interactive progress slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
            ),
            child: Slider(
              value: progress.clamp(0.0, 1.0),
              onChanged: onSeek != null && total > 0
                  ? (v) => onSeek!(Duration(milliseconds: (v * total).round()))
                  : null,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 4, 8),
            child: Row(
              children: [
                // Title / subtitle — tapping navigates to lecture
                Expanded(
                  child: GestureDetector(
                    onTap: onTap,
                    behavior: HitTestBehavior.opaque,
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
                        if (currentTopic != null)
                          Text(
                            'Now: $currentTopic',
                            key: TestKeys.miniPlayerTopic,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ),
                if (onShowTopics != null)
                  IconButton(
                    key: TestKeys.showTopics,
                    icon: const Icon(Icons.format_list_bulleted),
                    iconSize: 22,
                    visualDensity: VisualDensity.compact,
                    onPressed: onShowTopics,
                    tooltip: 'Topics',
                  ),
                if (onSkipBackward != null)
                  IconButton(
                    key: TestKeys.skipBackward,
                    icon: const Icon(Icons.replay_10),
                    iconSize: 22,
                    visualDensity: VisualDensity.compact,
                    onPressed: onSkipBackward,
                    tooltip: 'Back 15s',
                  ),
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else
                  IconButton(
                    key: TestKeys.playPause,
                    icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                    onPressed: onPlayPause,
                  ),
                if (onSkipForward != null)
                  IconButton(
                    key: TestKeys.skipForward,
                    icon: const Icon(Icons.forward_10),
                    iconSize: 22,
                    visualDensity: VisualDensity.compact,
                    onPressed: onSkipForward,
                    tooltip: 'Forward 15s',
                  ),
                if (onSetSpeed != null)
                  _SpeedButton(speed: speed, onSetSpeed: onSetSpeed!),
                if (onStop != null)
                  IconButton(
                    icon: const Icon(Icons.stop),
                    iconSize: 22,
                    visualDensity: VisualDensity.compact,
                    onPressed: onStop,
                    tooltip: 'Stop',
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedButton extends StatelessWidget {
  final double speed;
  final ValueChanged<double> onSetSpeed;

  const _SpeedButton({required this.speed, required this.onSetSpeed});

  @override
  Widget build(BuildContext context) {
    final label = speed == speed.truncateToDouble()
        ? '${speed.toInt()}×'
        : '${speed}×';
    return PopupMenuButton<double>(
      initialValue: speed,
      onSelected: onSetSpeed,
      tooltip: 'Playback speed',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Text(label, style: Theme.of(context).textTheme.labelMedium),
      ),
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

@Preview(name: 'MiniPlayer - playing')
Widget previewMiniPlayerPlaying() => MiniPlayer(
  title: 'In the Beginning',
  subtitle: 'Genesis Series',
  isPlaying: true,
  position: const Duration(minutes: 12),
  duration: const Duration(minutes: 45),
  speed: 1.0,
  onPlayPause: () {},
  onTap: () {},
  onStop: () {},
  onSkipForward: () {},
  onSkipBackward: () {},
  onSeek: (_) {},
  onSetSpeed: (_) {},
);

@Preview(name: 'MiniPlayer - paused, 1.5x')
Widget previewMiniPlayerPaused() => MiniPlayer(
  title: 'The Flood Narrative',
  isPlaying: false,
  position: const Duration(minutes: 3),
  duration: const Duration(minutes: 38),
  speed: 1.5,
  onPlayPause: () {},
  onTap: () {},
  onStop: () {},
  onSkipForward: () {},
  onSkipBackward: () {},
  onSeek: (_) {},
  onSetSpeed: (_) {},
);

@Preview(name: 'MiniPlayer - loading')
Widget previewMiniPlayerLoading() => MiniPlayer(
  title: 'In the Beginning',
  subtitle: 'Genesis Series',
  isPlaying: false,
  isLoading: true,
  position: Duration.zero,
  speed: 1.0,
  onPlayPause: () {},
  onTap: () {},
  onStop: () {},
  onSkipForward: () {},
  onSkipBackward: () {},
  onSeek: (_) {},
  onSetSpeed: (_) {},
);
