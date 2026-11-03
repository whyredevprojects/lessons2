import 'package:app_shell/lecture_library.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../pages/chapter_reader_page.dart';
import '../pages/search_page.dart';
import '../pages/text_home_page.dart';
import '../widgets/text_shell_scaffold.dart';
import 'text_routes.dart';

part 'text_router.g.dart';

/// Tabs, in order: the text (where the app opens), the lecture library
/// ("Classes"), favorites and progress.
@riverpod
GoRouter textRouter(Ref ref) {
  return GoRouter(
    initialLocation: TextRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            TextShellScaffold(navigationShell: navigationShell, state: state),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: TextRoutes.home,
                builder: (context, state) => const TextHomePage(),
                routes: [
                  GoRoute(
                    path: ':chapterKey',
                    builder: (context, state) => ChapterReaderPage(
                      chapterKey: state.pathParameters['chapterKey']!,
                      lineId: state.uri.queryParameters['line'],
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: TextRoutes.search,
                builder: (context, state) =>
                    SearchPage(initialQuery: state.uri.queryParameters['q']),
              ),
            ],
          ),
          StatefulShellBranch(routes: [lectureLibraryRoute()]),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favorites',
                builder: (context, state) => const FavoritesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/progress',
                builder: (context, state) => const ProgressPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
