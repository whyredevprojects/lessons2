import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  }) : _allTargets = [...breadcrumbTargets, UserTarget.navigationTag(tagId)];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(
      navigationChildrenProvider(UserTarget.navigationTag(tagId)),
    );
    final breadcrumbsAsync = ref.watch(breadcrumbsProvider(_allTargets));

    return PageScaffold(
      pageId: PageId.navigation,
      breadcrumbs: breadcrumbsAsync.value ?? [],
      onBreadcrumbTapped: (index) =>
          navigateToBreadcrumb(context, _allTargets, index),
      body: childrenAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (children) => NavigationTagScreen(
          children: children,
          onChildTapped: (child) =>
              navigateToChild(context, _allTargets, child),
          onPlayTapped: (child) =>
              openAndPlayLecture(context, ref, child.lecture, _allTargets),
        ),
      ),
    );
  }
}
