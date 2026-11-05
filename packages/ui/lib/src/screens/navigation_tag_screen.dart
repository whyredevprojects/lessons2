import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui/src/utils/duration_utils.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';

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

  const NavigationTagScreen({
    super.key,
    required this.children,
    required this.onChildTapped,
    this.onPlayTapped,
    this.lectureTileBuilder,
    this.header,
  });

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const Center(child: Text('No content available'));
    }

    final screenSize = screenSizeOf(context);
    final columns = gridColumnsFor(screenSize);
    final hPad = horizontalPaddingFor(screenSize);

    Widget tileAt(int index) => _NavigationChildTile(
      child: children[index],
      onTap: () => onChildTapped(children[index]),
      onPlayTapped: onPlayTapped != null && children[index] is LectureChild
          ? () => onPlayTapped!(children[index] as LectureChild)
          : null,
      lectureTileBuilder: lectureTileBuilder,
    );

    final header = this.header;
    if (columns == 1) {
      final offset = header == null ? 0 : 1;
      return ContentConstraint(
        child: ListView.builder(
          itemCount: children.length + offset,
          itemBuilder: (context, index) {
            if (index < offset) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: header,
              );
            }
            return tileAt(index - offset);
          },
        ),
      );
    }
    return ContentConstraint(
      child: CustomScrollView(
        slivers: [
          if (header != null)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(hPad, hPad / 2, hPad, 0),
              sliver: SliverToBoxAdapter(child: header),
            ),
          SliverPadding(
            padding: EdgeInsets.all(hPad),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 3.5,
              ),
              itemCount: children.length,
              itemBuilder: (context, index) => tileAt(index),
            ),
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

  const _NavigationChildTile({
    required this.child,
    required this.onTap,
    this.onPlayTapped,
    this.lectureTileBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final tileKey = switch (child) {
      SubTagChild(:final tag) => TestKeys.navigationChildTile(
        UserTarget.navigationTag(tag.id).key,
      ),
      LectureChild(:final lecture) => TestKeys.navigationChildTile(
        UserTarget.lecture(lecture.id).key,
      ),
      SeriesChild(:final series) => TestKeys.navigationChildTile(
        UserTarget.series(series.id).key,
      ),
      MetaTagChild(:final tag) => TestKeys.navigationChildTile(
        UserTarget.metaTag(tag.id).key,
      ),
    };
    final tile = switch (child) {
      SubTagChild(:final tag) => ListTile(
        key: tileKey,
        leading: const Icon(Icons.folder_outlined),
        title: Text(tag.title),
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
                    ? Text(formatLength(lecture.durationSeconds))
                    : null,
                trailing: const Icon(Icons.chevron_right),
                onTap: onTap,
              ),
      SeriesChild(:final series) => ListTile(
        key: tileKey,
        leading: const Icon(Icons.playlist_play),
        title: Text(series.title),
        subtitle: Text('${series.lectureRefs.length} parts'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
      MetaTagChild(:final tag) => ListTile(
        key: tileKey,
        leading: const Icon(Icons.label_outlined),
        title: Text(tag.title),
        subtitle: Text(tag.category),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    };

    // Wrap in Card for grid visual polish when in a multi-column grid
    if (gridColumnsFor(screenSizeOf(context)) > 1) {
      return Card(margin: EdgeInsets.zero, child: tile);
    }
    return tile;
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
  ],
  onChildTapped: (_) {},
);
