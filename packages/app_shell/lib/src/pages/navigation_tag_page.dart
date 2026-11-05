import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui/ui.dart';
import 'package:app_core/app_core.dart';

import '../router/navigation_utils.dart';
import '../widgets/download_actions.dart';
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
    final downloads = ref.watch(downloadsSupportedProvider);

    return PageScaffold(
      pageId: PageId.navigation,
      body: childrenAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data:
            (children) => NavigationTagScreen(
              children: children,
              header: downloads ? sectionDownloadBar(children) : null,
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

/// The bar that downloads a section's own classes (its direct children),
/// or null when it has none. Classes in its sub-sections and series are
/// not included, and the bar says so when there are any.
Widget? sectionDownloadBar(List<NavigationChild> children) {
  final lectures = [
    for (final c in children)
      if (c is LectureChild) c.lecture,
  ];
  if (lectures.isEmpty) return null;
  final byId = {for (final l in lectures) l.id: l};
  final nested = children.any((c) => c is! LectureChild);
  return GroupDownloadBar(
    title:
        lectures.length == 1
            ? '1 class listed here'
            : '${lectures.length} classes listed here',
    items: downloadItemsOf(lectures),
    lectureFor: (id) async => byId[id],
    caveat:
        nested ? "Classes in sub-sections and series aren't included." : null,
  );
}
