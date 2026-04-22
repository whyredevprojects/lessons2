import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/home_providers.dart';
import '../providers/recents_providers.dart';
import '../widgets/main_scaffold.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeDataProvider);
    final recentsAsync = ref.watch(recentsProvider);

    return MainScaffold(
      pageId: PageId.home,
      appBarActions: [
        if (!kIsWeb)
          IconButton(
            icon: const Icon(Icons.download_outlined),
            tooltip: 'Downloads',
            onPressed: () => context.push('/settings/downloads'),
          ),
      ],
      body: homeAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (homeData) {
          final recents = recentsAsync.value ?? [];
          final cappedRecents = recents.take(5).toList();
          return HomeScreen(
            homeData: homeData,
            recentItems: cappedRecents,
            onTopLevelItemTapped: (item) {
              switch (item.target) {
                case NavigationTagTarget(:final tagId):
                  context.go('/nav/$tagId');
                case MetaTagTarget(:final tagId):
                  context.go('/nav/$tagId');
              }
            },
            onRecentItemTapped:
                (item) => _navigateToTarget(context, item.target),
            onViewAllRecents: () => context.go('/recents'),
          );
        },
      ),
    );
  }

  void _navigateToTarget(BuildContext context, UserTarget target) {
    switch (target) {
      case LectureUserTarget(:final id):
        context.go('/lecture/$id');
      case SeriesUserTarget(:final id):
        context.go('/series/$id');
      case NavigationTagUserTarget(:final id):
        context.go('/nav/$id');
      case MetaTagUserTarget(:final id):
        context.go('/nav/$id');
    }
  }
}
