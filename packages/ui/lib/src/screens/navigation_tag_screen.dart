import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/src/utils/duration_utils.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';
import '../widgets/list_row.dart';
import '../widgets/more_group.dart';
import '../widgets/picking.dart';

class NavigationTagScreen extends StatelessWidget {
  final List<NavigationChild> children;
  final ValueChanged<NavigationChild> onChildTapped;
  final ValueChanged<LectureChild>? onPlayTapped;

  /// When provided, replaces the default ListTile for lecture children.
  /// The returned widget is responsible for its own tap and play handling.
  final Widget Function(BuildContext, Lecture)? lectureTileBuilder;

  /// Shown above the children, full width (e.g. a [BulkDownloadBar] for the
  /// section's own classes).
  final Widget? header;

  /// Which children go behind "More" (default: those marked `extra`,
  /// `NavigationChild.extra`). Order is kept within each part.
  final bool Function(NavigationChild)? isExtra;

  /// The "More" group's label (its count is appended).
  final String? moreLabel;

  /// Opens the "More" group (e.g. when the class being played is in it).
  final bool moreInitiallyExpanded;

  /// Picks children by the keys of their [NavigationChild.target]s; null
  /// when they can't be picked.
  final Picks? picks;

  const NavigationTagScreen({
    super.key,
    required this.children,
    required this.onChildTapped,
    this.onPlayTapped,
    this.lectureTileBuilder,
    this.header,
    this.isExtra,
    this.moreLabel,
    this.moreInitiallyExpanded = false,
    this.picks,
  });

  static bool _literalExtra(NavigationChild child) => child.extra;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return Center(child: Text(context.l10n.noContent));
    }

    final screenSize = screenSizeOf(context);
    // Classes are listed one to a line at any width, as in a series: their
    // titles can be long, and a grid's cells have one height.
    final columns = children.any((c) => c is LectureChild)
        ? 1
        : gridColumnsFor(screenSize);
    final hPad = horizontalPaddingFor(screenSize);
    final isExtra = this.isExtra ?? _literalExtra;
    final main = [
      for (final c in children)
        if (!isExtra(c)) c,
    ];
    final extras = [
      for (final c in children)
        if (isExtra(c)) c,
    ];

    Widget tile(List<NavigationChild> list, int index) {
      final child = list[index];
      final tile = _NavigationChildTile(
        child: child,
        onTap: () => onChildTapped(child),
        onPlayTapped: onPlayTapped != null && child is LectureChild
            ? () => onPlayTapped!(child)
            : null,
        lectureTileBuilder: lectureTileBuilder,
        inGrid: columns > 1,
        picks: picks,
      );
      return columns > 1
          ? tile
          : ListRow(last: index == list.length - 1, child: tile);
    }

    final header = this.header;
    final grid = columns == 1
        ? null
        : SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            // Two lines of name and one under it, whatever the column's width.
            mainAxisExtent: MediaQuery.textScalerOf(context).scale(96),
          );
    return ContentConstraint(
      child: CustomScrollView(
        slivers: [
          if (header != null)
            SliverPadding(
              padding: grid == null
                  ? EdgeInsets.symmetric(horizontal: hPad)
                  : EdgeInsets.fromLTRB(hPad, hPad / 2, hPad, 0),
              sliver: SliverToBoxAdapter(child: header),
            ),
          if (grid == null)
            SliverList.builder(
              itemCount: main.length,
              itemBuilder: (context, index) => tile(main, index),
            )
          else if (main.isNotEmpty)
            SliverPadding(
              padding: EdgeInsets.all(hPad),
              sliver: SliverGrid.builder(
                gridDelegate: grid,
                itemCount: main.length,
                itemBuilder: (context, index) => tile(main, index),
              ),
            ),
          if (extras.isNotEmpty)
            SliverMoreGroup(
              itemCount: extras.length,
              label: moreLabel,
              initiallyExpanded: moreInitiallyExpanded,
              collapsible: main.isNotEmpty,
              gridDelegate: grid,
              togglePadding: EdgeInsets.symmetric(horizontal: hPad),
              itemsPadding: grid == null
                  ? EdgeInsets.zero
                  : EdgeInsets.fromLTRB(
                      hPad,
                      main.isEmpty ? hPad : 8,
                      hPad,
                      hPad,
                    ),
              itemBuilder: (context, index) => tile(extras, index),
            ),
        ],
      ),
    );
  }
}

class _NavigationChildTile extends StatelessWidget {
  final NavigationChild child;
  final VoidCallback onTap;
  final VoidCallback? onPlayTapped;
  final Widget Function(BuildContext, Lecture)? lectureTileBuilder;
  final bool inGrid;
  final Picks? picks;

  const _NavigationChildTile({
    required this.child,
    required this.onTap,
    this.onPlayTapped,
    this.lectureTileBuilder,
    required this.inGrid,
    this.picks,
  });

  @override
  Widget build(BuildContext context) {
    final tileKey = TestKeys.navigationChildTile(child.target.key);
    // A grid's tiles are one height, with room for two lines.
    Text name(String title) => inGrid
        ? Text(title, maxLines: 2, overflow: TextOverflow.ellipsis)
        : Text(title);
    final tile = switch (child) {
      SubTagChild(:final tag) => ListTile(
        key: tileKey,
        leading: const Icon(Icons.folder_outlined),
        title: name(tag.title),
        subtitle: tag.description != null
            ? Text(
                tag.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
      LectureChild(:final lecture) =>
        lectureTileBuilder != null
            ? KeyedSubtree(
                key: tileKey,
                child: lectureTileBuilder!(context, lecture),
              )
            : ListTile(
                key: tileKey,
                leading: onPlayTapped != null
                    ? IconButton(
                        icon: const Icon(Icons.play_circle_outline),
                        onPressed: onPlayTapped,
                      )
                    : const Icon(Icons.play_circle_outline),
                title: Text(lecture.title),
                subtitle: lecture.durationSeconds > 0
                    ? Text(formatLength(context.l10n, lecture.durationSeconds))
                    : null,
                trailing: const Icon(Icons.chevron_right),
                onTap: onTap,
              ),
      SeriesChild(:final series) => ListTile(
        key: tileKey,
        leading: const Icon(Icons.playlist_play),
        title: name(series.title),
        subtitle: Text(
          [
            ?series.description,
            context.l10n.partCount(series.lectureRefs.length),
          ].join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
      MetaTagChild(:final tag) => ListTile(
        key: tileKey,
        leading: const Icon(Icons.label_outlined),
        title: name(tag.title),
        subtitle: Text(tag.category),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    };

    final row = Pickable(
      picks: picks,
      id: child.target.key,
      title: child.title,
      subtitle: switch (child) {
        SubTagChild(:final tag) => tag.description,
        LectureChild(:final lecture) when lecture.durationSeconds > 0 =>
          formatLength(context.l10n, lecture.durationSeconds),
        SeriesChild(:final series) => context.l10n.partCount(
          series.lectureRefs.length,
        ),
        _ => null,
      },
      child: tile,
    );
    // Wrap in Card for grid visual polish when in a multi-column grid
    if (inGrid) {
      return Card(margin: EdgeInsets.zero, child: row);
    }
    return row;
  }
}

@Preview(name: 'NavigationTagScreen - empty')
Widget previewNavigationTagEmpty() =>
    NavigationTagScreen(children: const [], onChildTapped: (_) {});

@Preview(name: 'NavigationTagScreen - mixed children')
Widget previewNavigationTagMixed() => NavigationTagScreen(
  children: const [
    NavigationChild.subTag(
      NavigationTag(
        id: 'genesis',
        title: 'Genesis',
        description: 'The book of beginnings',
      ),
    ),
    NavigationChild.lecture(
      Lecture(
        id: 'lec7',
        title: 'The Meaning of Shabbat',
        durationSeconds: 2400,
      ),
    ),
    NavigationChild.series(
      Series(
        id: 'series1',
        title: 'The Ten Commandments',
        lectureRefs: ['lec4', 'lec5', 'lec6'],
      ),
    ),
    NavigationChild.series(
      Series(
        id: 'series1_unedited',
        title: 'The Ten Commandments (unedited)',
        lectureRefs: ['lec4', 'lec5', 'lec6'],
        extra: true,
      ),
    ),
  ],
  onChildTapped: (_) {},
);
