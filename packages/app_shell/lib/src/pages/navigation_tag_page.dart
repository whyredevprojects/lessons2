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
    final target = UserTarget.navigationTag(tagId);
    final childrenAsync = ref.watch(navigationChildrenProvider(target));
    final downloads = ref.watch(downloadsSupportedProvider);
    final isExtraContent =
        ref.watch(isEffectivelyExtraProvider(target)).value ?? false;
    final playingInExtra =
        ref.watch(playingInsideExtraOfProvider(target)).value != null;

    return PageScaffold(
      pageId: PageId.navigation,
      body: childrenAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (children) => NavigationTagScreen(
          children: children,
          header: extraContentHeader(
            isExtraContent: isExtraContent,
            downloadBar: downloads
                ? sectionDownloadBar(
                    children,
                    // Nothing is extra relative to a page of extra content.
                    isExtra: isExtraContent ? (_) => false : null,
                  )
                : null,
          ),
          moreInitiallyExpanded: playingInExtra,
          onChildTapped: (child) => navigateTo(context, child),
          onPlayTapped: (child) =>
              openAndPlayLecture(context, ref, child.lecture),
          lectureTileBuilder: (ctx, lecture) => LectureTile(
            lecture: lecture,
            onTap: () => navigateToTarget(ctx, UserTarget.lecture(lecture.id)),
            onPlayTapped: () => openAndPlayLecture(ctx, ref, lecture),
          ),
        ),
      ),
    );
  }
}

/// A tag page's header: the [ExtraContentNotice] on a page of extra
/// content, then [downloadBar]; null when there is neither.
Widget? extraContentHeader({
  required bool isExtraContent,
  Widget? downloadBar,
}) {
  if (!isExtraContent) return downloadBar;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [const ExtraContentNotice(), ?downloadBar],
  );
}

/// The bar that downloads a section's own classes (its direct children),
/// or null when it has none. Classes in its sub-sections and series are
/// not included, nor are those behind "More" ([isExtra], by default the
/// children marked `extra`), and the bar says so when there are any.
Widget? sectionDownloadBar(
  List<NavigationChild> children, {
  bool Function(NavigationChild)? isExtra,
}) {
  final extra = isExtra ?? (NavigationChild c) => c.extra;
  final lectures = [
    for (final c in children)
      if (c is LectureChild && !extra(c)) c.lecture,
  ];
  if (lectures.isEmpty) return null;
  final byId = {for (final l in lectures) l.id: l};
  final nested = children.any((c) => c is! LectureChild);
  final underMore = children.any((c) => c is LectureChild && extra(c));
  return GroupDownloadBar(
    title: lectures.length == 1
        ? '1 class listed here'
        : '${lectures.length} classes listed here',
    items: downloadItemsOf(lectures),
    lectureFor: (id) async => byId[id],
    caveat: switch ((nested, underMore)) {
      (true, true) =>
        "Classes in sub-sections, series and under More aren't included.",
      (true, false) => "Classes in sub-sections and series aren't included.",
      (false, true) => "Classes under More aren't included.",
      (false, false) => null,
    },
  );
}
