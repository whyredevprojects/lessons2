import 'package:go_router/go_router.dart';

import '../pages/download_settings_page.dart';
import '../pages/home_page.dart';
import '../pages/lecture_page.dart';
import '../pages/meta_tag_page.dart';
import '../pages/navigation_tag_page.dart';
import '../pages/recents_page.dart';
import '../pages/series_page.dart';

/// The lecture library at `/`: home (the catalog's top level) with recents,
/// download settings, lectures, series, navigation and meta tags as child
/// routes. The pages and `navigation_utils` link to these exact paths, so a
/// shell that reuses the pages mounts this route as-is, in one branch.
GoRoute lectureLibraryRoute() {
  return GoRoute(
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
            (context, state) =>
                LecturePage(lectureId: state.pathParameters['lectureId']!),
      ),
      GoRoute(
        path: 'series/:seriesId',
        builder:
            (context, state) =>
                SeriesPage(seriesId: state.pathParameters['seriesId']!),
      ),
      GoRoute(
        path: 'nav/:tagId',
        builder:
            (context, state) =>
                NavigationTagPage(tagId: state.pathParameters['tagId']!),
      ),
      GoRoute(
        path: 'meta/:metaId',
        builder:
            (context, state) =>
                MetaTagPage(metaTagId: state.pathParameters['metaId']!),
      ),
    ],
  );
}
