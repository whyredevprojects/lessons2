import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/content_providers.dart';
import '../providers/favorites_providers.dart';
import '../providers/navigation_providers.dart';
import '../providers/recents_providers.dart';
import '../router/navigation_utils.dart';
import '../widgets/main_scaffold.dart';
import 'missing_content_actions.dart';

class SeriesPage extends ConsumerWidget {
  final String seriesId;

  const SeriesPage({super.key, required this.seriesId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seriesAsync = ref.watch(seriesProvider(seriesId));
    final lecturesAsync = ref.watch(seriesLecturesProvider(seriesId));
    final favAsync = ref.watch(
      isFavoritedProvider(UserTarget.series(seriesId)),
    );
    final isRecentAsync = ref.watch(
      isRecentProvider(UserTarget.series(seriesId)),
    );
    final breadcrumbsAsync = ref.watch(
      breadcrumbsProvider(UserTarget.series(seriesId)),
    );

    return PageScaffold(
      pageId: PageId.series,
      breadcrumbs: breadcrumbsAsync.value ?? [],
      onBreadcrumbTapped: (index) {
        final crumbs = breadcrumbsAsync.value;
        if (crumbs == null || index >= crumbs.length) return;
        navigateTo(context, crumbs[index].target, replace: true);
      },
      body: seriesAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error:
            (e, _) => ContentErrorWidget(
              error: e,
              onRetry: () => ref.invalidate(seriesProvider(seriesId)),
              actions: missingContentActions(
                context: context,
                ref: ref,
                error: e,
                target: UserTarget.series(seriesId),
                isFavorited: favAsync.value ?? false,
                isRecent: isRecentAsync.value ?? false,
              ),
            ),
        data:
            (series) => lecturesAsync.when(
              loading: () => const ContentLoadingIndicator(),
              error:
                  (e, _) => ContentErrorWidget(
                    error: e,
                    onRetry:
                        () => ref.invalidate(seriesLecturesProvider(seriesId)),
                  ),
              data:
                  (lectures) => SeriesScreen(
                    series: series,
                    lectures: lectures,
                    isFavorited: favAsync.value,
                    onLectureTapped:
                        (lecture) => context.go('/lecture/${lecture.id}'),
                    onPlayLectureTapped:
                        (lecture) => openAndPlayLecture(
                          context,
                          ref,
                          lecture,
                          seriesId: seriesId,
                        ),
                    onToggleFavorite: () {
                      if (favAsync.isLoading) return;
                      final target = UserTarget.series(seriesId);
                      final favNotifier = ref.read(favoritesProvider.notifier);
                      if (favAsync.value ?? false) {
                        favNotifier.remove(target);
                      } else {
                        favNotifier.add(target, series.title);
                      }
                    },
                  ),
            ),
      ),
    );
  }
}
