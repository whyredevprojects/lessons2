import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:l10n/l10n.dart';

import '../test_keys.dart';
import 'seek_slider.dart';
import 'speed_menu.dart';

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

  /// When a part of a class plays among others: they take the place of the
  /// 10 seconds back and forward. Null at the last one.
  final VoidCallback? onNextPart;
  final VoidCallback? onPreviousPart;

  /// Goes on in the class past the end of the part.
  final VoidCallback? onKeepListening;

  /// Opens the sleep timer, from the menu that has the speed too.
  final VoidCallback? onSleepTimer;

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
    this.onSleepTimer,
    this.onNextPart,
    this.onPreviousPart,
    this.onKeepListening,
    this.currentTopic,
    this.onShowTopics,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
          SeekSlider(
            position: position,
            duration: duration,
            onSeek: onSeek,
            theme: SliderTheme.of(context).copyWith(
              trackHeight: 2,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 4, 8),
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
                            context.l10n.nowTopic(currentTopic!),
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
                    tooltip: context.l10n.topics,
                  ),
                // Time runs left to right in every language.
                Row(
                  mainAxisSize: MainAxisSize.min,
                  textDirection: TextDirection.ltr,
                  children: [
                    if (onPreviousPart != null)
                      IconButton(
                        key: TestKeys.previousPart,
                        icon: const Icon(Icons.skip_previous),
                        iconSize: 26,
                        onPressed: onPreviousPart,
                        tooltip: context.l10n.playlistPreviousPart,
                      )
                    else if (onSkipBackward != null)
                      IconButton(
                        key: TestKeys.skipBackward,
                        icon: const Icon(Icons.replay_10),
                        iconSize: 22,
                        visualDensity: VisualDensity.compact,
                        onPressed: onSkipBackward,
                        tooltip: context.l10n.back10,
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
                    if (onPreviousPart != null)
                      IconButton(
                        key: TestKeys.nextPart,
                        icon: const Icon(Icons.skip_next),
                        iconSize: 26,
                        onPressed: onNextPart,
                        tooltip: context.l10n.playlistNextPart,
                      )
                    else if (onSkipForward != null)
                      IconButton(
                        key: TestKeys.skipForward,
                        icon: const Icon(Icons.forward_10),
                        iconSize: 22,
                        visualDensity: VisualDensity.compact,
                        onPressed: onSkipForward,
                        tooltip: context.l10n.forward10,
                      ),
                  ],
                ),
                if (onStop != null)
                  IconButton(
                    icon: const Icon(Icons.stop),
                    iconSize: 22,
                    visualDensity: VisualDensity.compact,
                    onPressed: onStop,
                    tooltip: context.l10n.stop,
                  ),
                if (onSetSpeed != null || onSleepTimer != null)
                  _PlayerMenu(
                    onKeepListening: onKeepListening,
                    speed: speed,
                    onSetSpeed: onSetSpeed,
                    onSleepTimer: onSleepTimer,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What is used less than the buttons of the bar, which has no room for more
/// on a small phone. A speed other than the usual one shows on its button.
class _PlayerMenu extends StatelessWidget {
  const _PlayerMenu({
    required this.onKeepListening,
    required this.speed,
    required this.onSetSpeed,
    required this.onSleepTimer,
  });

  final VoidCallback? onKeepListening;
  final double speed;
  final ValueChanged<double>? onSetSpeed;
  final VoidCallback? onSleepTimer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return PopupMenuButton<VoidCallback>(
      key: TestKeys.playerMenu,
      icon: onSetSpeed == null || speed == 1
          ? const Icon(Icons.more_vert)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.more_vert, size: 18),
                Text(
                  formatSpeed(speed),
                  textDirection: TextDirection.ltr,
                  // The button's room doesn't grow with the text.
                  textScaler: TextScaler.noScaling,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    height: 1,
                  ),
                ),
              ],
            ),
      padding: EdgeInsets.zero,
      iconSize: 22,
      style: IconButton.styleFrom(visualDensity: VisualDensity.compact),
      tooltip: l10n.moreActions,
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        if (onKeepListening != null)
          PopupMenuItem(
            value: onKeepListening,
            child: _MenuRow(Icons.queue_music, l10n.playlistKeepListening),
          ),
        if (onSetSpeed != null)
          PopupMenuItem(
            key: TestKeys.playerMenuSpeed,
            value: () => _pickSpeed(context),
            child: _MenuRow(
              Icons.speed,
              l10n.playbackSpeed,
              trailing: formatSpeed(speed),
            ),
          ),
        if (onSleepTimer != null)
          PopupMenuItem(
            key: TestKeys.playerMenuSleepTimer,
            value: onSleepTimer,
            child: _MenuRow(Icons.bedtime_outlined, l10n.sleepTimer),
          ),
      ],
    );
  }

  /// The speeds, in a menu where this one was.
  Future<void> _pickSpeed(BuildContext context) async {
    if (!context.mounted) return;
    final button = context.findRenderObject()! as RenderBox;
    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final picked = await showMenu<double>(
      context: context,
      position: RelativeRect.fromRect(
        button.localToGlobal(Offset.zero, ancestor: overlay) & button.size,
        Offset.zero & overlay.size,
      ),
      initialValue: speed,
      items: speedMenuItems(),
    );
    if (picked != null) onSetSpeed?.call(picked);
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.label, {this.trailing});

  final IconData icon;
  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      Icon(icon),
      Expanded(child: Text(label)),
      if (trailing case final trailing?)
        Text(trailing, textDirection: TextDirection.ltr),
    ],
  );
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
