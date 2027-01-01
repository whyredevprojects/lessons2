import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/src/utils/duration_utils.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';
import '../widgets/download_button.dart';
import '../widgets/lecture_length_with_download_mark.dart';
import '../widgets/list_row.dart';
import '../widgets/more_group.dart';
import '../widgets/picking.dart';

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

  /// Shown first, above the title (e.g. an [ExtraContentNotice]).
  final Widget? notice;

  /// The "More" group's label (its count is appended); it holds the
  /// lectures marked `extra`.
  final String? moreLabel;

  /// Opens the "More" group (e.g. when the class being played is in it).
  final bool moreInitiallyExpanded;

  /// Whether the listener finished a class, marked on its row.
  final bool Function(Lecture)? isCompleted;

  /// Picks classes by the keys of their targets; null when they can't be
  /// picked.
  final Picks? picks;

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
    this.notice,
    this.moreLabel,
    this.moreInitiallyExpanded = false,
    this.isCompleted,
    this.picks,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hPad = horizontalPaddingFor(screenSizeOf(context));

    final main = [
      for (final l in lectures)
        if (!l.extra) l,
    ];
    final extras = [
      for (final l in lectures)
        if (l.extra) l,
    ];
    final partsText = main.isEmpty || extras.isEmpty
        ? context.l10n.partCount(lectures.length)
        : context.l10n.partCountMore(
            context.l10n.partCount(main.length),
            extras.length,
          );

    // Numbered on from the main list, so numbers stay unique.
    Widget row(Lecture lecture, int number, {required bool last}) {
      final status = downloadStatusOf?.call(lecture);
      final tile = ListTile(
        key: TestKeys.seriesLectureTile(lecture.id),
        leading: CircleAvatar(
          radius: 16,
          child: isCompleted?.call(lecture) ?? false
              ? Icon(Icons.check, semanticLabel: context.l10n.doneWord)
              : Text('$number'),
        ),
        title: Text(lecture.title),
        subtitle: LectureLengthWithDownloadMark.orNull(
          subtitle: lecture.subtitle,
          durationSeconds: lecture.durationSeconds,
          status: status,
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
      return ListRow(
        last: last,
        // The list has the page's margins already.
        inset: 0,
        child: Pickable(
          picks: picks,
          id: UserTarget.lecture(lecture.id).key,
          title: lecture.title,
          subtitle: lecture.durationSeconds > 0
              ? formatLength(context.l10n, lecture.durationSeconds)
              : null,
          child: tile,
        ),
      );
    }

    return ContentConstraint(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(hPad, hPad, hPad, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (notice != null) ...[notice!, const SizedBox(height: 12)],
                  // Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              series.title,
                              style: theme.textTheme.headlineSmall,
                            ),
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
                        onPressed: isFavorited == null
                            ? null
                            : onToggleFavorite,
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
                    Text(
                      series.description!,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(partsText, style: theme.textTheme.bodySmall),
                  if (header != null) ...[const SizedBox(height: 8), header!],
                  const SizedBox(height: 16),
                  const Divider(),
                ],
              ),
            ),
          ),

          // Lecture list
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: hPad),
            sliver: SliverList.builder(
              itemCount: main.length,
              itemBuilder: (context, index) =>
                  row(main[index], index + 1, last: index == main.length - 1),
            ),
          ),
          if (extras.isNotEmpty)
            SliverMoreGroup(
              itemCount: extras.length,
              label: moreLabel,
              initiallyExpanded: moreInitiallyExpanded,
              collapsible: main.isNotEmpty,
              togglePadding: EdgeInsets.symmetric(horizontal: hPad),
              itemsPadding: EdgeInsets.symmetric(horizontal: hPad),
              itemBuilder: (context, index) => row(
                extras[index],
                main.length + index + 1,
                last: index == extras.length - 1,
              ),
            ),
          SliverPadding(padding: EdgeInsets.only(bottom: hPad)),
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
    description: 'An in-depth series examining all ten commandments and their relevance today.',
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
