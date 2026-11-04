import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';

import '../utils/duration_utils.dart';
import 'download_button.dart';

class LectureTileView extends StatelessWidget {
  final Lecture lecture;
  final bool isCompleted;

  /// Non-null means the lecture was partially played; renders a progress bar.
  final Duration? position;
  final VoidCallback? onTap;
  final VoidCallback? onPlayTapped;

  /// Shown as a small mark before the length (null: not downloaded).
  final DownloadStatus? downloadStatus;

  const LectureTileView({
    super.key,
    required this.lecture,
    this.isCompleted = false,
    this.position,
    this.onTap,
    this.onPlayTapped,
    this.downloadStatus,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalMs = lecture.durationSeconds * 1000;
    final posMs = position?.inMilliseconds ?? 0;
    final fraction = totalMs > 0 && posMs > 0
        ? (posMs / totalMs).clamp(0.0, 1.0)
        : null;

    final leading = _buildLeading(theme);

    final tile = ListTile(
      leading: leading,
      title: Text(lecture.title),
      subtitle: _subtitle(),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );

    if (fraction == null) return tile;

    return Stack(
      children: [
        tile,
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: LinearProgressIndicator(value: fraction, minHeight: 2),
        ),
      ],
    );
  }

  Widget? _subtitle() {
    final length = lecture.durationSeconds > 0
        ? formatDuration(lecture.durationSeconds)
        : null;
    final marked =
        downloadStatus == DownloadStatus.downloaded ||
        downloadStatus == DownloadStatus.downloading;
    if (!marked) return length == null ? null : Text(length);
    return Row(
      children: [
        DownloadStatusGlyph(status: downloadStatus),
        if (length != null) ...[const SizedBox(width: 4), Text(length)],
      ],
    );
  }

  Widget _buildLeading(ThemeData theme) {
    final playIcon = onPlayTapped != null
        ? IconButton(
            icon: const Icon(Icons.play_circle_outline),
            onPressed: onPlayTapped,
          )
        : const Padding(
            padding: EdgeInsets.all(8),
            child: Icon(Icons.play_circle_outline),
          );

    if (!isCompleted) return playIcon;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        playIcon,
        Positioned(
          right: 2,
          bottom: 2,
          child: CircleAvatar(
            radius: 7,
            backgroundColor: theme.colorScheme.surface,
            child: Icon(
              Icons.check_circle,
              size: 12,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
