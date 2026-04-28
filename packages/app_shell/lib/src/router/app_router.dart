import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../pages/download_settings_page.dart';
import '../pages/favorites_page.dart';
import '../pages/home_page.dart';
import '../pages/lecture_page.dart';
import '../pages/login_page.dart';
import '../pages/meta_tag_page.dart';
import '../pages/navigation_tag_page.dart';
import '../pages/recents_page.dart';
import '../pages/series_page.dart';
import '../widgets/main_scaffold.dart';
import 'navigation_utils.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder:
            (context, state, navigationShell) =>
                AppShellWrapper(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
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
                  if (!kIsWeb)
                    GoRoute(
                      path: 'lecture/:lectureId',
                      builder: (context, state) {
                        final lectureId = state.pathParameters['lectureId']!;
                        return LecturePage(
                          lectureId: lectureId,
                          breadcrumbTargets: const [],
                        );
                      },
                    ),
                  GoRoute(
                    path: 'series/:seriesId',
                    builder: (context, state) {
                      final seriesId = state.pathParameters['seriesId']!;
                      return SeriesPage(
                        seriesId: seriesId,
                        breadcrumbTargets: const [],
                      );
                    },
                  ),
                  GoRoute(
                    path: 'nav/:rest(.*)',
                    pageBuilder:
                        (context, state) => MaterialPage(
                          key: ValueKey(state.uri.toString()),
                          child: _NavDispatcher(state: state),
                        ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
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

class _NavDispatcher extends StatelessWidget {
  final GoRouterState state;

  const _NavDispatcher({required this.state});

  @override
  Widget build(BuildContext context) {
    final rest = state.pathParameters['rest']!;
    final segments = rest.split('/').where((s) => s.isNotEmpty).toList();

    if (segments.isEmpty) {
      return const Scaffold(body: Center(child: Text('Page not found')));
    }

    final lastSeg = segments.last;

    // Colon-form single-segment leaf: series:id, meta:id
    // Everything before it becomes breadcrumbs.
    if (lastSeg.contains(':')) {
      final leafResult = parseBreadcrumbSegment(lastSeg);
      if (leafResult.isError()) {
        return const Scaffold(body: Center(child: Text('Page not found')));
      }
      final breadcrumbResults =
          segments
              .sublist(0, segments.length - 1)
              .map(parseBreadcrumbSegment)
              .toList();
      if (breadcrumbResults.any((r) => r.isError())) {
        return const Scaffold(body: Center(child: Text('Page not found')));
      }
      final breadcrumbTargets =
          breadcrumbResults.map((r) => r.getOrNull()!).toList();
      final leafTarget = leafResult.getOrNull()!;
      return switch (leafTarget) {
        SeriesUserTarget(:final id) => SeriesPage(
          seriesId: id,
          breadcrumbTargets: breadcrumbTargets,
        ),
        MetaTagUserTarget(:final id) => MetaTagPage(
          metaTagId: id,
          breadcrumbTargets: breadcrumbTargets,
        ),
        _ => const Scaffold(body: Center(child: Text('Page not found'))),
      };
    }

    // Two-segment leaf: lecture/<id>, tag/<id>, meta/<id> (backwards compat)
    if (segments.length >= 2) {
      final leafType = segments[segments.length - 2];
      final leafId = lastSeg;
      final breadcrumbResults =
          segments
              .sublist(0, segments.length - 2)
              .map(parseBreadcrumbSegment)
              .toList();

      if (!breadcrumbResults.any((r) => r.isError())) {
        final breadcrumbTargets =
            breadcrumbResults.map((r) => r.getOrNull()!).toList();

        switch (leafType) {
          case 'lecture':
            return LecturePage(
              lectureId: leafId,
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
    }

    // Bare nav-tag leaf at any depth (including single-segment root tags).
    // Also makes mid-trail nav-tag breadcrumbs tappable.
    final leafResult = parseBreadcrumbSegment(lastSeg);
    if (leafResult.isSuccess()) {
      final leafTarget = leafResult.getOrNull()!;
      if (leafTarget is NavigationTagUserTarget) {
        final breadcrumbResults =
            segments
                .sublist(0, segments.length - 1)
                .map(parseBreadcrumbSegment)
                .toList();
        if (!breadcrumbResults.any((r) => r.isError())) {
          return NavigationTagPage(
            tagId: leafTarget.id,
            breadcrumbTargets:
                breadcrumbResults.map((r) => r.getOrNull()!).toList(),
          );
        }
      }
    }

    return const Scaffold(body: Center(child: Text('Page not found')));
  }
}
