import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui/src/utils/duration_utils.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';
import '../widgets/download_button.dart';

class SeriesScreen extends StatelessWidget {
  final Series series;
  final List<Lecture> lectures;

  /// null while the favorite state is loading (shows disabled neutral icon).
  final bool? isFavorited;
  final ValueChanged<Lecture> onLectureTapped;
  final ValueChanged<Lecture>? onPlayLectureTapped;
  final VoidCallback onToggleFavorite;

  /// Shown under the "N parts" line (e.g. a [BulkDownloadBar]).
  final Widget? header;

  /// Each class's download state, marked on its row (null: not shown).
  final DownloadStatus? Function(Lecture)? downloadStatusOf;

  const SeriesScreen({
    super.key,
    required this.series,
    required this.lectures,
    this.isFavorited,
    required this.onLectureTapped,
    this.onPlayLectureTapped,
    required this.onToggleFavorite,
    this.header,
    this.downloadStatusOf,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hPad = horizontalPaddingFor(screenSizeOf(context));

    return ContentConstraint(
      child: ListView(
        padding: EdgeInsets.all(hPad),
        children: [
          // Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(series.title, style: theme.textTheme.headlineSmall),
                    if (series.subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        series.subtitle!,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                key: TestKeys.favoriteToggle,
                onPressed: isFavorited == null ? null : onToggleFavorite,
                icon: Icon(
                  (isFavorited ?? false)
                      ? Icons.favorite
                      : Icons.favorite_outline,
                  color: (isFavorited ?? false)
                      ? theme.colorScheme.error
                      : null,
                ),
              ),
            ],
          ),

          if (series.description != null) ...[
            const SizedBox(height: 12),
            Text(series.description!, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: 8),
          Text('${lectures.length} parts', style: theme.textTheme.bodySmall),
          if (header != null) ...[const SizedBox(height: 8), header!],
          const SizedBox(height: 16),
          const Divider(),

          // Lecture list
          ...List.generate(lectures.length, (index) {
            final lecture = lectures[index];
            final length = lecture.durationSeconds > 0
                ? formatDuration(lecture.durationSeconds)
                : null;
            final status = downloadStatusOf?.call(lecture);
            final marked =
                status == DownloadStatus.downloaded ||
                status == DownloadStatus.downloading;
            return ListTile(
              key: TestKeys.seriesLectureTile(lecture.id),
              leading: CircleAvatar(radius: 16, child: Text('${index + 1}')),
              title: Text(lecture.title),
              subtitle: !marked
                  ? (length == null ? null : Text(length))
                  : Row(
                      children: [
                        DownloadStatusGlyph(status: status),
                        if (length != null) ...[
                          const SizedBox(width: 4),
                          Text(length),
                        ],
                      ],
                    ),
              trailing: onPlayLectureTapped != null
                  ? IconButton(
                      icon: const Icon(Icons.play_circle_outline),
                      onPressed: () => onPlayLectureTapped!(lecture),
                    )
                  : const Icon(Icons.play_circle_outline),
              onTap: () => onLectureTapped(lecture),
              contentPadding: EdgeInsets.zero,
            );
          }),
        ],
      ),
    );
  }
}

@Preview(name: 'SeriesScreen - not favorited')
Widget previewSeriesScreenDefault() => SeriesScreen(
  series: const Series(
    id: 'series1',
    title: 'The Ten Commandments',
    subtitle: 'A three-part exploration',
    description:
        'An in-depth series examining all ten commandments and their relevance today.',
    lectureRefs: ['lec4', 'lec5', 'lec6'],
  ),
  lectures: const [
    Lecture(id: 'lec4', title: 'Commandments 1-3', durationSeconds: 1800),
    Lecture(id: 'lec5', title: 'Commandments 4-7', durationSeconds: 2100),
    Lecture(id: 'lec6', title: 'Commandments 8-10', durationSeconds: 1680),
  ],
  onLectureTapped: (_) {},
  onToggleFavorite: () {},
);

@Preview(name: 'SeriesScreen - favorited')
Widget previewSeriesScreenFavorited() => SeriesScreen(
  series: const Series(
    id: 'series1',
    title: 'The Ten Commandments',
    subtitle: 'A three-part exploration',
    lectureRefs: ['lec4', 'lec5', 'lec6'],
  ),
  lectures: const [
    Lecture(id: 'lec4', title: 'Commandments 1-3', durationSeconds: 1800),
    Lecture(id: 'lec5', title: 'Commandments 4-7', durationSeconds: 2100),
    Lecture(id: 'lec6', title: 'Commandments 8-10', durationSeconds: 1680),
  ],
  isFavorited: true,
  onLectureTapped: (_) {},
  onToggleFavorite: () {},
);
