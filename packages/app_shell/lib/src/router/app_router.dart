import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:app_core/app_core.dart';

import '../library_config.dart';
import '../widgets/main_scaffold.dart';
import 'downloads_route.dart';
import 'library_paths.dart';
import 'library_tab.dart';
import 'settings_route.dart';
import 'shell_router.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  // Kept alive: one router for the app's life (a new one would lose the
  // navigation stack); disposed with the container.
  final tabs = ref.read(libraryTabsProvider);
  final router = shellRouter(
    homeLocation: LibraryPaths.home,
    initialLocation:
        tabs[tabs.startIndex(ref.read(appSettingsProvider).startDestination)]
            .location,
    routes: [
      downloadsRoute(),
      settingsRoute(),
      ...ref.read(libraryConfigProvider).fullPages,
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShellWrapper(navigationShell: navigationShell, state: state),
        branches: [
          for (final tab in tabs) StatefulShellBranch(routes: [tab.route]),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
