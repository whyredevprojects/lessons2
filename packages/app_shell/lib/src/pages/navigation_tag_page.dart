import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/navigation_providers.dart';
import '../router/navigation_utils.dart';
import '../widgets/main_scaffold.dart';

class NavigationTagPage extends ConsumerWidget {
  final String tagId;
  final List<UserTarget> breadcrumbTargets;
  final List<UserTarget> _allTargets;

  NavigationTagPage({
    super.key,
    required this.tagId,
    this.breadcrumbTargets = const [],
  }) : _allTargets = [
         ...breadcrumbTargets,
         UserTarget.navigationTag(tagId),
       ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(
      navigationChildrenProvider(UserTarget.navigationTag(tagId)),
    );
    final breadcrumbsAsync = ref.watch(breadcrumbsProvider(_allTargets));

    return MainScaffold(
      pageId: PageId.navigation,
      breadcrumbs: breadcrumbsAsync.value ?? [],
      onBreadcrumbTapped: (index) {
        final all = _allTargets;
        final targetSeg = breadcrumbSegmentFor(all[index]);
        final parentSegs = all.sublist(0, index).map(breadcrumbSegmentFor).toList();
        if (parentSegs.isEmpty) {
          context.go('/nav/$targetSeg');
        } else {
          context.go('/nav/${parentSegs.join("/")}/$targetSeg');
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
    final parentPath = _allTargets.map(breadcrumbSegmentFor).join('/');
    switch (child) {
      case SubTagChild(:final tag):
        context.go('/nav/$parentPath/tag/${tag.id}');
      case LectureChild(:final lecture):
        context.go('/nav/$parentPath/lecture/${lecture.id}');
      case SeriesChild(:final series):
        context.go('/nav/$parentPath/series/${series.id}');
      case MetaTagChild(:final tag):
        context.go('/nav/$parentPath/meta/${tag.id}');
    }
  }
}
