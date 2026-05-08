import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../pages/download_settings_page.dart';
import '../pages/favorites_page.dart';
import '../pages/home_page.dart';
import '../pages/lecture_page.dart';
import '../pages/meta_tag_page.dart';
import '../pages/navigation_tag_page.dart';
import '../pages/progress_page.dart';
import '../pages/recents_page.dart';
import '../pages/series_page.dart';
import '../providers/app_settings_provider.dart';
import '../widgets/main_scaffold.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  var initialRedirectDone = false;
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      if (state.matchedLocation != '/' || initialRedirectDone) return null;
      initialRedirectDone = true;
      return switch (ref.read(startDestinationProvider)) {
        'progress' => '/progress',
        'favorites' => '/favorites',
        _ => null,
      };
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder:
            (context, state, navigationShell) =>
                AppShellWrapper(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            observers: [getBranchObserver(NavDestination.home.navIndex)],
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomePage(),
                routes: [
                  GoRoute(
                    path: 'recents',
                    builder: (context, state) => const RecentsPage(),
                  ),
                  GoRoute(
                    path: 'settings/downloads',
                    builder: (context, state) => const DownloadSettingsPage(),
                  ),
                  GoRoute(
                    path: 'lecture/:lectureId',
                    builder:
                        (context, state) => LecturePage(
                          lectureId: state.pathParameters['lectureId']!,
                        ),
                  ),
                  GoRoute(
                    path: 'series/:seriesId',
                    builder:
                        (context, state) => SeriesPage(
                          seriesId: state.pathParameters['seriesId']!,
                        ),
                  ),
                  GoRoute(
                    path: 'nav/:tagId',
                    builder:
                        (context, state) => NavigationTagPage(
                          tagId: state.pathParameters['tagId']!,
                        ),
                  ),
                  GoRoute(
                    path: 'meta/:metaId',
                    builder:
                        (context, state) => MetaTagPage(
                          metaTagId: state.pathParameters['metaId']!,
                        ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [getBranchObserver(NavDestination.progress.navIndex)],
            routes: [
              GoRoute(
                path: '/progress',
                builder: (context, state) => const ProgressPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [getBranchObserver(NavDestination.favorites.navIndex)],
            routes: [
              GoRoute(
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
