import 'package:cached_network_image/cached_network_image.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';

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
    return CustomScrollView(
      slivers: [
        // Hero image
        if (homeData.heroImageUrl != null)
          SliverAppBar(
            expandedHeight: 200,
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
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recently Played', style: theme.textTheme.titleMedium),
                  if (onViewAllRecents != null)
                    TextButton(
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

        // Top-level sections
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text('Browse', style: theme.textTheme.titleMedium),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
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
        ),

        const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
      ],
    );
  }
}

class _TopLevelCard extends StatelessWidget {
  final TopLevelItem item;
  final VoidCallback onTap;

  const _TopLevelCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (item.imageUrl != null)
              CachedNetworkImage(
                imageUrl: item.imageUrl!,
                height: 140,
                fit: BoxFit.cover,
                placeholder:
                    (_, __) => Container(
                      height: 140,
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                errorWidget:
                    (_, __, ___) => Container(
                      height: 140,
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.image_not_supported),
                    ),
              ),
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
