import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/navigation_providers.dart';
import '../widgets/main_scaffold.dart';

class NavigationTagPage extends ConsumerWidget {
  final String tagId;
  final List<String> breadcrumbTagIds;

  const NavigationTagPage({
    super.key,
    required this.tagId,
    this.breadcrumbTagIds = const [],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(navigationChildrenProvider(tagId));

    final allTagIds = [...breadcrumbTagIds, tagId];
    final breadcrumbsAsync = ref.watch(breadcrumbsProvider(allTagIds));

    return MainScaffold(
      pageId: PageId.navigation,
      breadcrumbs: breadcrumbsAsync.value ?? [],
      onBreadcrumbTapped: (index) {
        final targetTagId = allTagIds[index];
        final parentTagIds = allTagIds.sublist(0, index);
        if (parentTagIds.isEmpty) {
          context.go('/nav/$targetTagId');
        } else {
          context.go('/nav/${parentTagIds.join("/")}/$targetTagId');
        }
      },
      body: childrenAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (children) => NavigationTagScreen(
          children: children,
          onChildTapped: (child) => _navigateToChild(context, child),
        ),
      ),
    );
  }

  void _navigateToChild(BuildContext context, NavigationChild child) {
    final parentPath =
        breadcrumbTagIds.isEmpty
            ? tagId
            : '${breadcrumbTagIds.join("/")}/$tagId';

    switch (child) {
      case SubTagChild(:final tag):
        context.go('/nav/$parentPath/tag/${tag.id}');
      case LectureChild(:final lecture):
        context.go('/nav/$parentPath/lecture/${lecture.id}');
      case SeriesChild(:final series):
        context.go('/nav/$parentPath/series/${series.id}');
    }
  }
}
