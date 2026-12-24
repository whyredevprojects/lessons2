import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:app_core/app_core.dart';

import '../library_config.dart';
import '../widgets/main_scaffold.dart';
import 'downloads_route.dart';
import 'lecture_library_route.dart';
import 'library_paths.dart';
import 'settings_route.dart';
import 'shell_router.dart';
import 'tab_routes.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  // Kept alive: one router for the app's life (a new one would lose the
  // navigation stack); disposed with the container.
  final router = shellRouter(
    homeLocation: LibraryPaths.home,
    initialLocation: NavDestination.byName(
      ref.read(appSettingsProvider).startDestination,
    ).route,
    routes: [
      downloadsRoute(),
      settingsRoute(),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShellWrapper(navigationShell: navigationShell, state: state),
        // In NavDestination's order.
        branches: [
          StatefulShellBranch(
            routes: [
              lectureLibraryRoute(
                extra: ref.read(libraryConfigProvider).routes,
              ),
            ],
          ),
          StatefulShellBranch(routes: [progressRoute()]),
          StatefulShellBranch(routes: [favoritesRoute()]),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
