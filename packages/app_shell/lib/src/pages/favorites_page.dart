import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';
import 'package:app_core/app_core.dart';

import '../router/library_paths.dart';
import '../router/navigation_utils.dart';
import '../widgets/main_scaffold.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key, this.inLibrary = false});

  /// Whether it is a page of the library's, not a tab of its own.
  final bool inLibrary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);

    return PageScaffold(
      pageId: PageId.favorites,
      body: favoritesAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (favorites) => FavoritesScreen(
          favorites: favorites,
          // From a tab of its own, a jump to the library's tab.
          onItemTapped: (item) => inLibrary
              ? navigateToTarget(context, item.target)
              : jumpToTarget(context, item.target),
          onExplorePressed: () => context.go(LibraryPaths.home),
        ),
      ),
    );
  }
}
