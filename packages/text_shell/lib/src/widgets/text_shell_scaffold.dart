import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/text_playback.dart';
import '../providers/text_providers.dart';
import '../router/text_routes.dart';
import '../router/text_tabs.dart';
import 'from_start_bar.dart';

final _tabs = [for (final t in TextTab.values) t.navTab];

/// The text shell's scaffold: tabs, breadcrumbs on the lecture library's
/// pages, and the mini player, which opens the followed chapter when the
/// playing class reads one (else the class's page), with the standing
/// "From start of class" offer ([FromStartBar]) attached under it.
class TextShellScaffold extends ConsumerStatefulWidget {
  const TextShellScaffold({
    super.key,
    required this.navigationShell,
    required this.state,
  });

  final StatefulNavigationShell navigationShell;
  final GoRouterState state;

  @override
  ConsumerState<TextShellScaffold> createState() => _TextShellScaffoldState();
}

class _TextShellScaffoldState extends ConsumerState<TextShellScaffold> {
  StatefulNavigationShell get navigationShell => widget.navigationShell;
  GoRouterState get state => widget.state;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Bring back the last class, paused where it stopped; follow it in the
      // chapter last read when it reads that chapter (playingChapter checks).
      final lastRead = ref.read(textSettingsProvider).lastRead;
      if (lastRead != null && ref.read(followedChapterProvider) == null) {
        ref.read(followedChapterProvider.notifier).set(lastRead.chapterKey);
      }
      ref.read(playbackProvider.notifier).restoreLast();
    });
  }

  Future<void> _onNavLongPress(int index) async {
    final tab = TextTab.values[index];
    if (await confirmStartScreen(context, tab.label)) {
      await ref
          .read(appSettingsProvider.notifier)
          .setStartDestination(tab.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Keeps automatic downloads running (a one-off read would let them go
    // idle); they start with the shell, next to restoreLast().
    ref.listen(autoDownloadControllerProvider, (_, __) {});
    final currentLecture = ref.watch(
      playbackProvider.select((s) => s.currentLecture),
    );
    final target = deriveTarget(state);
    final breadcrumbs = target == null
        ? const <NavigationCrumb>[]
        : ref.watch(breadcrumbsProvider(target)).value ?? const [];
    final onCurrentLecturePage =
        target is LectureUserTarget && target.id == currentLecture?.id;

    return AppScaffold(
      title: ref.watch(textShellTitleProvider),
      breadcrumbs: breadcrumbs,
      tabs: _tabs,
      currentNavIndex: navigationShell.currentIndex,
      onNavLongPress: _onNavLongPress,
      onNavIndexChanged: (i) => navigationShell.goBranch(
        i,
        initialLocation: i == navigationShell.currentIndex,
      ),
      onBreadcrumbTapped: (index) {
        if (index < breadcrumbs.length) {
          navigateTo(context, breadcrumbs[index].target);
        }
      },
      appBarActions: const [DownloadsAction()],
      bottomBar: currentLecture == null || onCurrentLecturePage
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PlaybackMiniPlayer(
                  onTap: () => _openPlaying(currentLecture.id),
                ),
                // The intro offer of a line tap, part of the player area.
                const FromStartBar(),
              ],
            ),
      body: navigationShell,
    );
  }

  Future<void> _openPlaying(String lectureId) async {
    final place = await ref.read(textPlaybackProvider).placeOfPlaying();
    if (!context.mounted) return;
    context.go(
      place == null
          ? '/lecture/$lectureId'
          : TextRoutes.chapter(place.chapterKey, lineId: place.lineId),
    );
  }
}
