import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui/ui.dart';

import '../providers/navigation_providers.dart';
import '../router/navigation_utils.dart';
import '../widgets/lecture_tile.dart';
import '../widgets/main_scaffold.dart';

class NavigationTagPage extends ConsumerWidget {
  final String tagId;

  const NavigationTagPage({super.key, required this.tagId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(
      navigationChildrenProvider(UserTarget.navigationTag(tagId)),
    );
    final breadcrumbsAsync = ref.watch(
      breadcrumbsProvider(UserTarget.navigationTag(tagId)),
    );

    return PageScaffold(
      pageId: PageId.navigation,
      breadcrumbs: breadcrumbsAsync.value ?? [],
      onBreadcrumbTapped: (index) {
        final crumbs = breadcrumbsAsync.value;
        if (crumbs == null || index >= crumbs.length) return;
        navigateTo(context, crumbs[index].target, replace: true);
      },
      body: childrenAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data:
            (children) => NavigationTagScreen(
              children: children,
              onChildTapped: (child) => navigateTo(context, child),
              onPlayTapped:
                  (child) => openAndPlayLecture(context, ref, child.lecture),
              lectureTileBuilder:
                  (ctx, lecture) => LectureTile(
                    lecture: lecture,
                    onTap:
                        () => navigateToTarget(
                          ctx,
                          UserTarget.lecture(lecture.id),
                        ),
                    onPlayTapped: () => openAndPlayLecture(ctx, ref, lecture),
                  ),
            ),
      ),
    );
  }
}
