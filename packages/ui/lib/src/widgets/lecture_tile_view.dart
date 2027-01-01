import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';

import 'download_button.dart';
import 'lecture_length_with_download_mark.dart';
import 'list_row.dart';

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
      subtitle: LectureLengthWithDownloadMark.orNull(
        subtitle: lecture.subtitle,
        durationSeconds: lecture.durationSeconds,
        status: downloadStatus,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );

    if (fraction == null) return tile;
    // In place of the line between rows, where there is one.
    final rows = ListRowTheme.maybeOf(context);

    return Stack(
      children: [
        tile,
        Positioned(
          left: rows == null ? 0 : 16,
          right: rows == null ? 0 : 16,
          bottom: 0,
          // Time runs left to right in every language.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 2,
              backgroundColor: rows?.line,
            ),
          ),
        ),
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
        PositionedDirectional(
          end: 2,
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
