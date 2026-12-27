import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui/ui.dart';
import 'package:app_core/app_core.dart';
import 'package:l10n/l10n.dart';

import '../router/navigation_utils.dart';
import '../widgets/download_actions.dart';
import '../widgets/lecture_tile.dart';
import '../widgets/main_scaffold.dart';
import '../widgets/page_actions.dart';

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
            header: extraContentHeader(
              isExtraContent: isExtraContent,
              actions: PageActions(page: target, picks: picks, favorite: true),
              downloadBar: downloads
                  ? sectionDownloadBar(
                      context.l10n,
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

/// A tag page's header: the [ExtraContentNotice] on a page of extra
/// content, then what can be done with the page, then [downloadBar].
Widget extraContentHeader({
  required bool isExtraContent,
  required Widget actions,
  Widget? downloadBar,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    if (isExtraContent) ...[
      const ExtraContentNotice(),
      const SizedBox(height: 8),
    ],
    actions,
    ?downloadBar,
  ],
);

/// The bar that downloads a section's own classes (its direct children),
/// or null when it has none. Classes in its sub-sections and series are
/// not included, nor are those behind "More" ([isExtra], by default the
/// children marked `extra`), and the bar says so when there are any.
Widget? sectionDownloadBar(
  AppLocalizations words,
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
    title: words.classesListedHere(lectures.length),
    items: downloadItemsOf(lectures),
    lectureFor: (id) async => byId[id],
    caveat: switch ((nested, underMore)) {
      (true, true) => words.caveatAll,
      (true, false) => words.caveatNested,
      (false, true) => words.caveatMore,
      (false, false) => null,
    },
  );
}
