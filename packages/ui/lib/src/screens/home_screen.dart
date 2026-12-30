import 'package:cached_network_image/cached_network_image.dart';
import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';
import '../widgets/more_group.dart';

class HomeScreen extends StatelessWidget {
  final HomeData homeData;
  final List<RecentItem> recentItems;
  final ValueChanged<TopLevelItem> onTopLevelItemTapped;
  final ValueChanged<RecentItem> onRecentItemTapped;
  final VoidCallback? onViewAllRecents;

  /// Shown at the top of the page, above everything but the hero image.
  final Widget? header;

  /// The "More" group's label (its count is appended); it holds the
  /// top-level items marked `extra`.
  final String? moreLabel;

  /// Opens the "More" group (e.g. when the class being played is in it).
  final bool moreInitiallyExpanded;

  const HomeScreen({
    super.key,
    required this.homeData,
    this.recentItems = const [],
    required this.onTopLevelItemTapped,
    required this.onRecentItemTapped,
    this.onViewAllRecents,
    this.header,
    this.moreLabel,
    this.moreInitiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenSize = screenSizeOf(context);
    final hPad = horizontalPaddingFor(screenSize);
    final columns = gridColumnsFor(screenSize);
    final heroHeight = switch (screenSize) {
      ScreenSize.compact => 200.0,
      ScreenSize.medium => 260.0,
      ScreenSize.expanded => 320.0,
    };
    final main = [
      for (final item in homeData.topLevelItems)
        if (!item.extra) item,
    ];
    final extras = [
      for (final item in homeData.topLevelItems)
        if (item.extra) item,
    ];
    // Cards are for pictures. With none on the page the items are plain rows,
    // as on the pages under this one; one picture (even under "More") makes
    // them all cards, so that the two never mix.
    final asCards = homeData.topLevelItems.any((i) => i.imageUrl != null);
    // Two lines of title (16 at a line height of 1.5) and the row's own
    // padding.
    final tileHeight = 16 + 3 * MediaQuery.textScalerOf(context).scale(16);
    final gridDelegate = asCards
        ? SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 3 / 2,
          )
        : SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            mainAxisExtent: tileHeight,
          );
    // A row brings its own side padding.
    final listPad = asCards ? hPad : 0.0;
    Widget listItem(TopLevelItem item) => asCards
        ? Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _TopLevelCard(
              item: item,
              onTap: () => onTopLevelItemTapped(item),
            ),
          )
        : _TopLevelRow(item: item, onTap: () => onTopLevelItemTapped(item));
    Widget gridItem(TopLevelItem item) => asCards
        ? _TopLevelCard(
            item: item,
            onTap: () => onTopLevelItemTapped(item),
            gridMode: true,
          )
        : Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: _TopLevelRow(
              item: item,
              onTap: () => onTopLevelItemTapped(item),
              height: tileHeight,
            ),
          );

    return ContentConstraint(
      child: CustomScrollView(
        slivers: [
          // Hero image
          if (homeData.heroImageUrl != null)
            SliverAppBar(
              expandedHeight: heroHeight,
              floating: false,
              pinned: false,
              flexibleSpace: FlexibleSpaceBar(
                background: CachedNetworkImage(
                  imageUrl: homeData.heroImageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.image_not_supported, size: 48),
                  ),
                ),
              ),
            ),

          if (header != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 0),
                child: header,
              ),
            ),

          // Recents section
          if (recentItems.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.recentlyPlayed,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (onViewAllRecents != null)
                      TextButton(
                        key: TestKeys.recentsViewAll,
                        onPressed: onViewAllRecents,
                        child: Text(context.l10n.viewAll),
                      ),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final item = recentItems[index];
                return ListTile(
                  key: TestKeys.recentItemTile(item.targetKey),
                  leading: const Icon(Icons.history),
                  title: Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => onRecentItemTapped(item),
                );
              }, childCount: recentItems.length),
            ),
          ],

          // Browse section header
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 8),
              child: Text(
                context.l10n.browse,
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),

          // Browse items — list on compact, grid on medium/expanded
          if (columns == 1)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: listPad),
              sliver: SliverList.builder(
                itemCount: main.length,
                itemBuilder: (context, index) => listItem(main[index]),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              sliver: SliverGrid.builder(
                gridDelegate: gridDelegate,
                itemCount: main.length,
                itemBuilder: (context, index) => gridItem(main[index]),
              ),
            ),

          // Extra items, behind "More"
          if (extras.isNotEmpty)
            SliverMoreGroup(
              itemCount: extras.length,
              label: moreLabel,
              initiallyExpanded: moreInitiallyExpanded,
              collapsible: main.isNotEmpty,
              gridDelegate: columns == 1 ? null : gridDelegate,
              togglePadding: EdgeInsets.fromLTRB(
                hPad,
                columns == 1 ? 0 : 12,
                hPad,
                0,
              ),
              itemsPadding: columns == 1
                  ? EdgeInsets.symmetric(horizontal: listPad)
                  : EdgeInsets.fromLTRB(hPad, main.isEmpty ? 0 : 8, hPad, 0),
              itemBuilder: (context, index) => columns == 1
                  ? listItem(extras[index])
                  : gridItem(extras[index]),
            ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
    );
  }
}

class _TopLevelRow extends StatelessWidget {
  final TopLevelItem item;
  final VoidCallback onTap;

  /// A grid tile's height, with room for two lines of title. Null in a list,
  /// where the title takes the lines it needs.
  final double? height;

  const _TopLevelRow({required this.item, required this.onTap, this.height});

  @override
  Widget build(BuildContext context) => ListTile(
    key: TestKeys.topLevelTile(item.id),
    // Centers the title in the tile.
    minTileHeight: height,
    title: Text(
      item.title,
      maxLines: height == null ? null : 2,
      overflow: height == null ? null : TextOverflow.ellipsis,
    ),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}

class _TopLevelCard extends StatelessWidget {
  final TopLevelItem item;
  final VoidCallback onTap;
  final bool gridMode;

  const _TopLevelCard({
    required this.item,
    required this.onTap,
    this.gridMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget? imageWidget;
    if (item.imageUrl != null) {
      imageWidget = CachedNetworkImage(
        imageUrl: item.imageUrl!,
        height: gridMode ? null : 140,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          height: gridMode ? null : 140,
          color: theme.colorScheme.surfaceContainerHighest,
        ),
        errorWidget: (_, __, ___) => Container(
          height: gridMode ? null : 140,
          color: theme.colorScheme.surfaceContainerHighest,
          child: const Icon(Icons.image_not_supported),
        ),
      );
    }

    return Card(
      key: TestKeys.topLevelTile(item.id),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: gridMode
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (imageWidget != null) Expanded(child: imageWidget),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      item.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (imageWidget != null) imageWidget,
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(item.title, style: theme.textTheme.titleMedium),
                  ),
                ],
              ),
      ),
    );
  }
}

const _previewHomeData = HomeData(
  topLevelItems: [
    TopLevelItem(
      id: 'top_torah',
      title: 'Torah Study',
      target: TopLevelTarget.navigationTag('torah'),
    ),
    TopLevelItem(
      id: 'top_philosophy',
      title: 'Jewish Philosophy',
      target: TopLevelTarget.navigationTag('philosophy'),
    ),
    TopLevelItem(
      id: 'top_holidays',
      title: 'Holidays & Shabbat',
      target: TopLevelTarget.navigationTag('holidays'),
    ),
    TopLevelItem(
      id: 'top_archive',
      title: 'Archive',
      target: TopLevelTarget.navigationTag('archive'),
      extra: true,
    ),
  ],
);

@Preview(name: 'HomeScreen - no recents')
Widget previewHomeScreenNoRecents() => HomeScreen(
  homeData: _previewHomeData,
  onTopLevelItemTapped: (_) {},
  onRecentItemTapped: (_) {},
);

@Preview(name: 'HomeScreen - with recents')
Widget previewHomeScreenWithRecents() => HomeScreen(
  homeData: _previewHomeData,
  recentItems: [
    RecentItem.of(
      target: const UserTarget.lecture('lec1'),
      title: 'In the Beginning',
      playedAt: DateTime(2024, 3, 10),
    ),
    RecentItem.of(
      target: const UserTarget.lecture('lec9'),
      title: 'The Seder Night',
      playedAt: DateTime(2024, 3, 9),
    ),
  ],
  onTopLevelItemTapped: (_) {},
  onRecentItemTapped: (_) {},
  onViewAllRecents: () {},
);
