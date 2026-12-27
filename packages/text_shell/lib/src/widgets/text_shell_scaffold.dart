import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart';

import '../providers/text_playback.dart';
import '../providers/text_providers.dart';
import '../router/text_routes.dart';
import '../router/text_tabs.dart';
import 'from_start_bar.dart';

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

  /// Before the session brings back the last class (paused where it
  /// stopped): follow it in the chapter last read when it reads that
  /// chapter (playingChapter checks).
  static void _followLastRead(WidgetRef ref) {
    final lastRead = ref.read(textSettingsProvider).lastRead;
    if (lastRead != null && ref.read(followedChapterProvider) == null) {
      ref.read(followedChapterProvider.notifier).set(lastRead.chapterKey);
    }
  }

  Future<void> _onNavLongPress(int index) async {
    final tab = TextTab.values[index];
    if (await confirmStartScreen(context, tab.label(context.l10n))) {
      await ref
          .read(appSettingsProvider.notifier)
          .setStartDestination(tab.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    assert(
      navigationShell.route.branches.length == TextTab.values.length,
      'One branch per TextTab, in its order',
    );
    final currentLecture = ref.watch(
      playbackProvider.select((s) => s.currentLecture),
    );
    final startTab = TextTab.byName(
      ref.watch(appSettingsProvider.select((s) => s.startDestination)),
    );
    final title = ref.watch(textShellTitleProvider);
    final target = deriveTarget(state);
    final breadcrumbs = target == null
        ? const <NavigationCrumb>[]
        : ref.watch(breadcrumbsProvider(target)).value ?? const [];
    final onCurrentLecturePage =
        target is LectureUserTarget && target.id == currentLecture?.id;

    // The class's page has the player, unless it is scrolled out of view.
    final showPagePlayer = onCurrentLecturePage
        ? ref.watch(hiddenPlayersProvider.select((h) => h[currentLecture!.id]))
        : null;

    return PlaybackSessionHost(
      beforeRestore: _followLastRead,
      child: TabBackScope(
        navigationShell: navigationShell,
        startIndex: startTab.index,
        child: AppScaffold(
          title: title,
          menu: AppMenu(title: title),
          breadcrumbs: breadcrumbs,
          tabs: [for (final t in TextTab.values) t.navTab(context.l10n)],
          currentNavIndex: navigationShell.currentIndex,
          onNavLongPress: _onNavLongPress,
          onNavIndexChanged: (i) => navigationShell.goBranch(
            i,
            initialLocation: i == navigationShell.currentIndex,
          ),
          onBack: tabBack(context),
          // Back to the crumb's page when the tab has it, else a jump to it.
          onBreadcrumbTapped: (index) {
            if (index < breadcrumbs.length) {
              openCrumb(
                context,
                navigationShell
                    .route
                    .branches[navigationShell.currentIndex]
                    .navigatorKey
                    .currentState,
                LibraryPaths.child(breadcrumbs[index].target),
              );
            }
          },
          appBarActions: const [DownloadsAction()],
          bottomBar:
              currentLecture == null ||
                  (onCurrentLecturePage && showPagePlayer == null)
              ? null
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PlaybackMiniPlayer(
                      onTap:
                          showPagePlayer ??
                          () => _openPlaying(currentLecture.id),
                    ),
                    // The intro offer of a line tap, part of the player area.
                    const FromStartBar(),
                  ],
                ),
          body: navigationShell,
        ),
      ),
    );
  }

  /// The followed chapter (a jump to the Text tab, at [/text, chapter]), or
  /// the class's page: over the current page in the Classes tab, else a
  /// jump to that tab.
  Future<void> _openPlaying(String lectureId) async {
    final place = await ref.read(textPlaybackProvider).placeOfPlaying();
    if (!mounted) return;
    if (place != null) {
      context.go(TextRoutes.chapter(place.chapterKey, lineId: place.lineId));
    } else if (navigationShell.currentIndex == TextTab.classes.index) {
      navigateToTarget(context, UserTarget.lecture(lectureId));
    } else {
      jumpToTarget(context, UserTarget.lecture(lectureId));
    }
  }
}
