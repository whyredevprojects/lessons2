import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/recents_providers.dart';
import '../widgets/main_scaffold.dart';

class RecentsPage extends ConsumerWidget {
  const RecentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentsAsync = ref.watch(recentsProvider);

    return MainScaffold(
      pageId: PageId.recents,
      body: recentsAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (recents) => RecentsScreen(
          recents: recents,
          onItemTapped: (item) => _navigateToTarget(context, item.target),
        ),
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
