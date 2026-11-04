import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:app_core/app_core.dart';

import '../pages/favorites_page.dart';
import '../pages/progress_page.dart';
import '../widgets/main_scaffold.dart';
import 'downloads_route.dart';
import 'lecture_library_route.dart';
import 'material_route.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    errorPageBuilder: materialErrorPage,
    initialLocation:
        NavDestination.byName(
          ref.read(appSettingsProvider).startDestination,
        ).route,
    routes: [
      downloadsRoute(),
      StatefulShellRoute.indexedStack(
        builder:
            (context, state, navigationShell) =>
                AppShellWrapper(navigationShell: navigationShell, state: state),
        branches: [
          StatefulShellBranch(routes: [lectureLibraryRoute()]),
          StatefulShellBranch(
            routes: [
              materialRoute(
                path: '/progress',
                builder: (context, state) => const ProgressPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              materialRoute(
                path: '/favorites',
                builder: (context, state) => const FavoritesPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
