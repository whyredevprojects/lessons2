import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../providers/text_providers.dart';
import '../widgets/text_shell_scaffold.dart';
import 'text_routes.dart';
import 'text_tabs.dart';

part 'text_router.g.dart';

/// The tabs ([textTabsProvider]); the Downloads page opens over them. The app
/// opens on the saved start screen (a long-press on a tab), the text by
/// default; the text opens at the last place read, else at the contents.
@Riverpod(keepAlive: true)
GoRouter textRouter(Ref ref) {
  // Kept alive: one router for the app's life (a new one would lose the
  // navigation stack); disposed with the container.
  final tabs = ref.read(textTabsProvider);
  final start = tabs.startIndex(ref.read(appSettingsProvider).startDestination);
  final lastRead = ref.read(textSettingsProvider).lastRead;
  final router = shellRouter(
    homeLocation: TextRoutes.home,
    initialLocation: start == 0 && lastRead != null
        ? TextRoutes.chapter(lastRead.chapterKey, lineId: lastRead.lineId)
        : tabs[start].location,
    routes: [
      // Over the shell, full screen: Back returns to the tab it came from.
      downloadsRoute(homeLocation: TextRoutes.home),
      settingsRoute(homeLocation: TextRoutes.home),
      ...ref.read(libraryConfigProvider).fullPages,
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            TextShellScaffold(navigationShell: navigationShell, state: state),
        branches: [
          for (final tab in tabs) StatefulShellBranch(routes: [tab.route]),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
