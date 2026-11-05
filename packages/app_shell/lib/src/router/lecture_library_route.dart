import 'package:go_router/go_router.dart';

import '../pages/home_page.dart';
import '../pages/lecture_page.dart';
import '../pages/meta_tag_page.dart';
import '../pages/navigation_tag_page.dart';
import '../pages/recents_page.dart';
import '../pages/series_page.dart';
import 'downloads_route.dart';
import 'material_route.dart';

/// The lecture library at `/`: home (the catalog's top level) with recents,
/// lectures, series, navigation and meta tags as child
/// routes. The pages and `navigation_utils` link to these exact paths, so a
/// shell that reuses the pages mounts this route as-is, in one branch.
GoRoute lectureLibraryRoute() {
  return materialRoute(
    path: '/',
    builder: (context, state) => const HomePage(),
    routes: [
      materialRoute(
        path: 'recents',
        builder: (context, state) => const RecentsPage(),
      ),
      // The Downloads page's old path, kept for links to it.
      materialRoute(
        path: 'settings/downloads',
        redirect: (context, state) => downloadsPath,
      ),
      materialRoute(
        path: 'lecture/:lectureId',
        builder:
            (context, state) =>
                LecturePage(lectureId: state.pathParameters['lectureId']!),
      ),
      materialRoute(
        path: 'series/:seriesId',
        builder:
            (context, state) =>
                SeriesPage(seriesId: state.pathParameters['seriesId']!),
      ),
      materialRoute(
        path: 'nav/:tagId',
        builder:
            (context, state) =>
                NavigationTagPage(tagId: state.pathParameters['tagId']!),
      ),
      materialRoute(
        path: 'meta/:metaId',
        builder:
            (context, state) =>
                MetaTagPage(metaTagId: state.pathParameters['metaId']!),
      ),
    ],
  );
}
