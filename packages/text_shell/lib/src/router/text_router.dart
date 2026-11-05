import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../pages/chapter_reader_page.dart';
import '../pages/text_home_page.dart';
import '../providers/text_providers.dart';
import '../widgets/text_shell_scaffold.dart';
import 'text_routes.dart';
import 'text_tabs.dart';

part 'text_router.g.dart';

/// Tabs, in order ([TextTab]): the text, the lecture library ("Classes"),
/// favorites and progress; the Downloads page opens over them. The app
/// opens on the saved start screen (a long-press on a tab), the text by
/// default; the text opens at the last place read, else at the contents.
@riverpod
GoRouter textRouter(Ref ref) {
  final tab = TextTab.byName(ref.read(appSettingsProvider).startDestination);
  final lastRead = ref.read(textSettingsProvider).lastRead;
  return GoRouter(
    errorPageBuilder: materialErrorPage,
    initialLocation: tab == TextTab.text && lastRead != null
        ? TextRoutes.chapter(lastRead.chapterKey, lineId: lastRead.lineId)
        : tab.route,
    routes: [
      // Over the shell, full screen: Back returns to the tab it came from.
      downloadsRoute(),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            TextShellScaffold(navigationShell: navigationShell, state: state),
        branches: [
          StatefulShellBranch(
            routes: [
              materialRoute(
                path: TextRoutes.home,
                builder: (context, state) => const TextHomePage(),
                routes: [
                  materialRoute(
                    path: ':chapterKey',
                    builder: (context, state) => ChapterReaderPage(
                      chapterKey: state.pathParameters['chapterKey']!,
                      lineId: state.uri.queryParameters['line'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(routes: [lectureLibraryRoute()]),
          StatefulShellBranch(
            routes: [
              materialRoute(
                path: '/favorites',
                builder: (context, state) => const FavoritesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              materialRoute(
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
