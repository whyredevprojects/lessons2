import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/text_providers.dart';
import '../router/text_routes.dart';

const _tabs = <NavTab>[
  NavTab(
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book,
    label: 'Text',
  ),
  NavTab(
    icon: Icons.headphones_outlined,
    selectedIcon: Icons.headphones,
    label: 'Classes',
    destinationKey: TestKeys.navHome,
  ),
  NavTab(
    icon: Icons.favorite_outline,
    selectedIcon: Icons.favorite,
    label: 'Favorites',
    destinationKey: TestKeys.navFavorites,
  ),
  NavTab(
    icon: Icons.trending_up_outlined,
    selectedIcon: Icons.trending_up,
    label: 'Progress',
    destinationKey: TestKeys.navProgress,
  ),
];

/// The text shell's scaffold: tabs, breadcrumbs on the lecture library's
/// pages, and the mini player, which opens the followed chapter when the
/// playing class reads one (else the class's page).
class TextShellScaffold extends ConsumerWidget {
  const TextShellScaffold({
    super.key,
    required this.navigationShell,
    required this.state,
  });

  final StatefulNavigationShell navigationShell;
  final GoRouterState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLecture = ref.watch(
      playbackProvider.select((s) => s.currentLecture),
    );
    final target = deriveTarget(state);
    final breadcrumbs = target == null
        ? const <NavigationCrumb>[]
        : ref.watch(breadcrumbsProvider(target)).value ?? const [];
    final path = state.uri.path;
    final onCurrentLecturePage =
        target is LectureUserTarget && target.id == currentLecture?.id;

    final List<Widget>? actions = path == TextRoutes.home
        ? [
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Search the text',
              onPressed: () => context.go(TextRoutes.search),
            ),
          ]
        : lectureLibraryAppBarActions(context, path);

    return AppScaffold(
      title: ref.watch(textShellTitleProvider),
      breadcrumbs: breadcrumbs,
      tabs: _tabs,
      currentNavIndex: navigationShell.currentIndex,
      onNavIndexChanged: (i) => navigationShell.goBranch(
        i,
        initialLocation: i == navigationShell.currentIndex,
      ),
      onBreadcrumbTapped: (index) {
        if (index < breadcrumbs.length) {
          navigateTo(context, breadcrumbs[index].target);
        }
      },
      appBarActions: actions,
      bottomBar: currentLecture == null || onCurrentLecturePage
          ? null
          : PlaybackMiniPlayer(
              onTap: () => _openPlaying(context, ref, currentLecture.id),
            ),
      body: navigationShell,
    );
  }

  Future<void> _openPlaying(
    BuildContext context,
    WidgetRef ref,
    String lectureId,
  ) async {
    final chapters =
        (await ref.read(lectureChaptersProvider.future))[lectureId] ??
        const <String>[];
    if (!context.mounted) return;
    final followed = ref.read(followedChapterProvider);
    final key = chapters.contains(followed) ? followed : chapters.firstOrNull;
    context.go(key == null ? '/lecture/$lectureId' : TextRoutes.chapter(key));
  }
}
