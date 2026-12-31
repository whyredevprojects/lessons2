import 'package:go_router/go_router.dart';

import '../pages/home_page.dart';
import '../pages/lecture_page.dart';
import '../pages/meta_tag_page.dart';
import '../pages/navigation_tag_page.dart';
import '../pages/recents_page.dart';
import '../pages/series_page.dart';
import 'downloads_route.dart';

/// The lecture library at `/`: home (the catalog's top level) with recents,
/// lectures, series, navigation and meta tags as child
/// routes. The pages and `navigation_utils` link to these exact paths, so a
/// shell that reuses the pages mounts this route as-is, in one branch.
///
/// [pages] are the app's own, beside them.
GoRoute lectureLibraryRoute({List<GoRoute> pages = const []}) {
  return GoRoute(
    path: '/',
    builder: (context, state) => const HomePage(),
    routes: [
      GoRoute(
        path: 'recents',
        builder: (context, state) => const RecentsPage(),
      ),
      // The Downloads page's old path, kept for links to it.
      GoRoute(
        path: 'settings/downloads',
        redirect: (context, state) => downloadsPath,
      ),
      GoRoute(
        path: 'lecture/:lectureId',
        builder: (context, state) => LecturePage(
          lectureId: state.pathParameters['lectureId']!,
          at: switch (int.tryParse(state.uri.queryParameters['t'] ?? '')) {
            final s? when s > 0 => Duration(seconds: s),
            _ => null,
          },
        ),
      ),
      GoRoute(
        path: 'series/:seriesId',
        builder: (context, state) =>
            SeriesPage(seriesId: state.pathParameters['seriesId']!),
      ),
      GoRoute(
        path: 'nav/:tagId',
        builder: (context, state) =>
            NavigationTagPage(tagId: state.pathParameters['tagId']!),
      ),
      GoRoute(
        path: 'meta/:metaId',
        builder: (context, state) =>
            MetaTagPage(metaTagId: state.pathParameters['metaId']!),
      ),
      ...pages,
    ],
  );
}
