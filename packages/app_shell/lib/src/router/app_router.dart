import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../pages/download_settings_page.dart';
import '../pages/favorites_page.dart';
import '../pages/home_page.dart';
import '../pages/lecture_page.dart';
import '../pages/navigation_tag_page.dart';
import '../pages/recents_page.dart';
import '../pages/series_page.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomePage()),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => const FavoritesPage(),
      ),
      GoRoute(
        path: '/recents',
        builder: (context, state) => const RecentsPage(),
      ),
      GoRoute(
        path: '/settings/downloads',
        builder: (context, state) => const DownloadSettingsPage(),
      ),
      if (!kIsWeb)
        GoRoute(
          path: '/lecture/:lectureId',
          builder: (context, state) {
            final lectureId = state.pathParameters['lectureId']!;
            return LecturePage(
              lectureId: lectureId,
              breadcrumbTagIds: const [],
            );
          },
        ),
      GoRoute(
        path: '/series/:seriesId',
        builder: (context, state) {
          final seriesId = state.pathParameters['seriesId']!;
          return SeriesPage(seriesId: seriesId, breadcrumbTagIds: const []);
        },
      ),
      GoRoute(
        path: '/nav/:rest(.*)',
        builder: (context, state) {
          final rest = state.pathParameters['rest']!;
          final segments = rest.split('/').where((s) => s.isNotEmpty).toList();

          if (segments.length >= 2) {
            final leafType = segments[segments.length - 2];
            final leafId = segments.last;
            final tagIds = segments.sublist(0, segments.length - 2);

            switch (leafType) {
              case 'lecture':
                return LecturePage(lectureId: leafId, breadcrumbTagIds: tagIds);
              case 'series':
                return SeriesPage(seriesId: leafId, breadcrumbTagIds: tagIds);
              case 'tag':
                return NavigationTagPage(
                  tagId: leafId,
                  breadcrumbTagIds: tagIds,
                );
            }
          }

          // Single segment = tag ID
          if (segments.length == 1) {
            return NavigationTagPage(
              tagId: segments.first,
              breadcrumbTagIds: const [],
            );
          }

          // Fallback
          return const Scaffold(body: Center(child: Text('Page not found')));
        },
      ),
    ],
  );
}
