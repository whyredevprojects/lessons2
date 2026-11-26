import 'package:data_models/data_models.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';
import 'package:app_core/app_core.dart';

import '../router/library_paths.dart';
import '../router/navigation_utils.dart';
import '../widgets/main_scaffold.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeDataProvider);
    final recentsAsync = ref.watch(recentsProvider);
    // Open "More" when the class being played is under one of its items.
    final playingInExtra =
        ref.watch(playingInsideExtraOfProvider(null)).value != null;

    return PageScaffold(
      pageId: PageId.home,
      body: homeAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (homeData) {
          final recents = recentsAsync.value ?? [];
          final cappedRecents = recents.take(5).toList();
          return HomeScreen(
            homeData: homeData,
            recentItems: cappedRecents,
            moreInitiallyExpanded: playingInExtra,
            onTopLevelItemTapped: (item) {
              context.push(switch (item.target) {
                NavigationTagTarget(:final tagId) => LibraryPaths.navigationTag(
                  tagId,
                ),
                MetaTagTarget(:final tagId) => LibraryPaths.metaTag(tagId),
              });
            },
            onRecentItemTapped: (item) =>
                navigateToTarget(context, item.target),
            onViewAllRecents: () => context.push(LibraryPaths.recents),
          );
        },
      ),
    );
  }
}
