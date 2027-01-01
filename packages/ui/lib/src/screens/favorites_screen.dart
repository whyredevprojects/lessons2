import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';
import '../widgets/list_row.dart';

class FavoritesScreen extends StatelessWidget {
  final List<FavoriteItem> favorites;
  final ValueChanged<FavoriteItem> onItemTapped;
  final VoidCallback? onExplorePressed;

  const FavoritesScreen({
    super.key,
    required this.favorites,
    required this.onItemTapped,
    this.onExplorePressed,
  });

  @override
  Widget build(BuildContext context) {
    if (favorites.isEmpty) {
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
              context.l10n.noFavorites,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.noFavoritesDetail,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            if (onExplorePressed != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onExplorePressed,
                child: Text(context.l10n.exploreLibrary),
              ),
            ],
          ],
        ),
      );
    }

    return ContentConstraint(
      child: ListView.builder(
        itemCount: favorites.length,
        itemBuilder: (context, index) {
          final item = favorites[index];
          return ListRow(
            last: index == favorites.length - 1,
            child: ListTile(
              key: TestKeys.favoriteItemTile(item.targetKey),
              leading: const Icon(Icons.favorite, color: Colors.red),
              title: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => onItemTapped(item),
            ),
          );
        },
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
