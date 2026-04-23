import 'package:cached_network_image/cached_network_image.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';

class HomeScreen extends StatelessWidget {
  final HomeData homeData;
  final List<RecentItem> recentItems;
  final ValueChanged<TopLevelItem> onTopLevelItemTapped;
  final ValueChanged<RecentItem> onRecentItemTapped;
  final VoidCallback? onViewAllRecents;

  const HomeScreen({
    super.key,
    required this.homeData,
    this.recentItems = const [],
    required this.onTopLevelItemTapped,
    required this.onRecentItemTapped,
    this.onViewAllRecents,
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
                  placeholder:
                      (_, __) => Container(
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                  errorWidget:
                      (_, __, ___) => Container(
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: const Icon(Icons.image_not_supported, size: 48),
                      ),
                ),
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
                      'Recently Played',
                      style: theme.textTheme.titleMedium,
                    ),
                    if (onViewAllRecents != null)
                      TextButton(
                        key: TestKeys.recentsViewAll,
                        onPressed: onViewAllRecents,
                        child: const Text('View All'),
                      ),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final item = recentItems[index];
                return ListTile(
                  key: TestKeys.recentItemTile(item.target.key),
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
              child: Text('Browse', style: theme.textTheme.titleMedium),
            ),
          ),

          // Browse cards — list on compact, grid on medium/expanded
          if (columns == 1)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final item = homeData.topLevelItems[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _TopLevelCard(
                      item: item,
                      onTap: () => onTopLevelItemTapped(item),
                    ),
                  );
                }, childCount: homeData.topLevelItems.length),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 3 / 2,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final item = homeData.topLevelItems[index];
                  return _TopLevelCard(
                    item: item,
                    onTap: () => onTopLevelItemTapped(item),
                    gridMode: true,
                  );
                }, childCount: homeData.topLevelItems.length),
              ),
            ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
    );
  }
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
        placeholder:
            (_, __) => Container(
              height: gridMode ? null : 140,
              color: theme.colorScheme.surfaceContainerHighest,
            ),
        errorWidget:
            (_, __, ___) => Container(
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
        child:
            gridMode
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
                      child: Text(
                        item.title,
                        style: theme.textTheme.titleMedium,
                      ),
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
