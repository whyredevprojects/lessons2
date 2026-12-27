import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui/ui.dart';
import 'package:app_core/app_core.dart';

import '../router/navigation_utils.dart';
import '../widgets/lecture_tile.dart';
import '../widgets/main_scaffold.dart';
import '../widgets/page_actions.dart';
import 'navigation_tag_page.dart' show extraContentHeader;

class MetaTagPage extends ConsumerWidget {
  final String metaTagId;

  const MetaTagPage({super.key, required this.metaTagId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = UserTarget.metaTag(metaTagId);
    final childrenAsync = ref.watch(navigationChildrenProvider(target));
    final isExtraContent =
        ref.watch(isEffectivelyExtraProvider(target)).value ?? false;
    final playingInExtra =
        ref.watch(playingInsideExtraOfProvider(target)).value != null;

    return PageScaffold(
      pageId: PageId.metaTag,
      body: childrenAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (children) => Picking(
          actions: pickActions(
            context,
            ref,
            page: target,
            order: [for (final c in children) c.target],
          ),
          builder: (context, picks) => NavigationTagScreen(
            children: children,
            picks: picks,
            isExtra: _extraChildren(ref, children),
            header: extraContentHeader(
              isExtraContent: isExtraContent,
              actions: PageActions(page: target, picks: picks, favorite: true),
            ),
            moreInitiallyExpanded: playingInExtra,
            onChildTapped: (child) => navigateTo(context, child),
            onPlayTapped: (child) =>
                openAndPlayLecture(context, ref, child.lecture),
            lectureTileBuilder: (ctx, lecture) => LectureTile(
              lecture: lecture,
              onTap: () =>
                  navigateToTarget(ctx, UserTarget.lecture(lecture.id)),
              onPlayTapped: () => openAndPlayLecture(ctx, ref, lecture),
            ),
          ),
        ),
      ),
    );
  }
}

/// Which of a meta tag's [children] go behind "More": those effectively
/// extra (a meta tag cuts across the tree, so a child's own flag is not
/// enough). Null (the children's own flag) while that is loading.
bool Function(NavigationChild)? _extraChildren(
  WidgetRef ref,
  List<NavigationChild> children,
) {
  final extraKeys = <String>{};
  for (final child in children) {
    final target = child.target;
    final extra = ref.watch(isEffectivelyExtraProvider(target));
    if (!extra.hasValue) return null;
    if (extra.requireValue) extraKeys.add(target.key);
  }
  return (child) => extraKeys.contains(child.target.key);
}
