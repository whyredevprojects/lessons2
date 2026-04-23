import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../pages/download_settings_page.dart';
import '../pages/favorites_page.dart';
import '../pages/home_page.dart';
import '../pages/lecture_page.dart';
import '../pages/meta_tag_page.dart';
import '../pages/navigation_tag_page.dart';
import '../pages/recents_page.dart';
import '../pages/series_page.dart';
import 'navigation_utils.dart';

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
              breadcrumbTargets: const [],
            );
          },
        ),
      GoRoute(
        path: '/series/:seriesId',
        builder: (context, state) {
          final seriesId = state.pathParameters['seriesId']!;
          return SeriesPage(seriesId: seriesId, breadcrumbTargets: const []);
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
            final breadcrumbResults = segments
                .sublist(0, segments.length - 2)
                .map(parseBreadcrumbSegment)
                .toList();

            if (breadcrumbResults.any((r) => r.isError())) {
              return const Scaffold(
                body: Center(child: Text('Page not found')),
              );
            }

            final breadcrumbTargets =
                breadcrumbResults.map((r) => r.getOrNull()!).toList();

            switch (leafType) {
              case 'lecture':
                return LecturePage(
                  lectureId: leafId,
                  breadcrumbTargets: breadcrumbTargets,
                );
              case 'series':
                return SeriesPage(
                  seriesId: leafId,
                  breadcrumbTargets: breadcrumbTargets,
                );
              case 'tag':
                return NavigationTagPage(
                  tagId: leafId,
                  breadcrumbTargets: breadcrumbTargets,
                );
              case 'meta':
                return MetaTagPage(
                  metaTagId: leafId,
                  breadcrumbTargets: breadcrumbTargets,
                );
            }
          }

          if (segments.length == 1) {
            final result = parseBreadcrumbSegment(segments.first);
            if (result.isError()) {
              return const Scaffold(
                body: Center(child: Text('Page not found')),
              );
            }
            final target = result.getOrNull()!;
            return switch (target) {
              NavigationTagUserTarget(:final id) =>
                NavigationTagPage(tagId: id, breadcrumbTargets: const []),
              MetaTagUserTarget(:final id) =>
                MetaTagPage(metaTagId: id, breadcrumbTargets: const []),
              _ => const Scaffold(
                body: Center(child: Text('Page not found')),
              ),
            };
          }

          return const Scaffold(body: Center(child: Text('Page not found')));
        },
      ),
    ],
  );
}
