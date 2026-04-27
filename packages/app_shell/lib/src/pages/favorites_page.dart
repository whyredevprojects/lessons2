import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui/ui.dart';

import '../providers/favorites_providers.dart';
import '../router/navigation_utils.dart';
import '../widgets/main_scaffold.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);

    return PageScaffold(
      pageId: PageId.favorites,
      body: favoritesAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data:
            (favorites) => FavoritesScreen(
              favorites: favorites,
              onItemTapped:
                  (item) => navigateToTargetWithBreadcrumbs(
                    context,
                    item.target,
                    BreadcrumbRef.toTargets(item.breadcrumbs),
                  ),
            ),
      ),
    );
  }
}
