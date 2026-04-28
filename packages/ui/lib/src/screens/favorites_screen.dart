import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';

class FavoritesScreen extends StatelessWidget {
  final List<FavoriteItem> favorites;
  final ValueChanged<FavoriteItem> onItemTapped;
  final bool showCloudBackupBanner;
  final VoidCallback? onBannerDismissed;
  final VoidCallback? onBannerLoginTapped;

  const FavoritesScreen({
    super.key,
    required this.favorites,
    required this.onItemTapped,
    this.showCloudBackupBanner = false,
    this.onBannerDismissed,
    this.onBannerLoginTapped,
  });

  @override
  Widget build(BuildContext context) {
    if (favorites.isEmpty && !showCloudBackupBanner) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_outline,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No favorites yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the heart icon on a lecture or series to save it here.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final bannerCount = showCloudBackupBanner ? 1 : 0;
    return ContentConstraint(
      child: ListView.builder(
        itemCount: favorites.length + bannerCount,
        itemBuilder: (context, index) {
          if (showCloudBackupBanner && index == 0) {
            return _CloudBackupBanner(
              onDismissed: onBannerDismissed,
              onLoginTapped: onBannerLoginTapped,
              message: 'Sign in to back up your favorites to the cloud.',
            );
          }
          final item = favorites[index - bannerCount];
          return ListTile(
            key: TestKeys.favoriteItemTile(item.targetKey),
            leading: const Icon(Icons.favorite, color: Colors.red),
            title: Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => onItemTapped(item),
          );
        },
      ),
    );
  }
}

class _CloudBackupBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onDismissed;
  final VoidCallback? onLoginTapped;

  const _CloudBackupBanner({
    required this.message,
    this.onDismissed,
    this.onLoginTapped,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Icon(
              Icons.cloud_upload_outlined,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: onLoginTapped,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Sign in'),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: onDismissed,
              tooltip: 'Dismiss',
            ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'FavoritesScreen - empty')
Widget previewFavoritesEmpty() =>
    FavoritesScreen(favorites: const [], onItemTapped: (_) {});

@Preview(name: 'FavoritesScreen - with items')
Widget previewFavoritesWithItems() => FavoritesScreen(
  favorites: [
    FavoriteItem.of(
      target: const UserTarget.lecture('lec1'),
      title: 'In the Beginning',
      savedAt: DateTime(2024, 1, 1),
    ),
    FavoriteItem.of(
      target: const UserTarget.series('series1'),
      title: 'The Ten Commandments',
      savedAt: DateTime(2024, 1, 2),
    ),
    FavoriteItem.of(
      target: const UserTarget.lecture('lec7'),
      title: 'The Meaning of Shabbat',
      savedAt: DateTime(2024, 1, 3),
    ),
  ],
  onItemTapped: (_) {},
);
