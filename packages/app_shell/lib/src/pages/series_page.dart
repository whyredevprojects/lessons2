import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/content_providers.dart';
import '../providers/favorites_providers.dart';
import '../providers/navigation_providers.dart';
import '../router/navigation_utils.dart';
import '../widgets/main_scaffold.dart';

class SeriesPage extends ConsumerWidget {
  final String seriesId;
  final List<UserTarget> breadcrumbTargets;

  const SeriesPage({
    super.key,
    required this.seriesId,
    this.breadcrumbTargets = const [],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seriesAsync = ref.watch(seriesProvider(seriesId));
    final lecturesAsync = ref.watch(seriesLecturesProvider(seriesId));
    final favAsync = ref.watch(
      isFavoritedProvider(UserTarget.series(seriesId)),
    );
    final breadcrumbsAsync =
        breadcrumbTargets.isNotEmpty
            ? ref.watch(breadcrumbsProvider(breadcrumbTargets))
            : null;

    return PageScaffold(
      pageId: PageId.series,
      breadcrumbs: breadcrumbsAsync?.value ?? [],
      breadcrumbsIncludeCurrentPage: false,
      onBreadcrumbTapped: (index) {
        if (breadcrumbTargets.isEmpty) return;
        navigateToBreadcrumb(context, breadcrumbTargets, index);
      },
      body: seriesAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data:
            (series) => lecturesAsync.when(
              loading: () => const ContentLoadingIndicator(),
              error: (e, _) => ContentErrorWidget(error: e),
              data:
                  (lectures) => SeriesScreen(
                    series: series,
                    lectures: lectures,
                    isFavorited: favAsync.value,
                    onLectureTapped: (lecture) {
                      final segs = [
                        ...breadcrumbTargets.map(breadcrumbSegmentFor),
                        breadcrumbSegmentFor(UserTarget.series(seriesId)),
                      ];
                      context.push(
                        '/nav/${segs.join("/")}/lecture/${lecture.id}',
                      );
                    },
                    onToggleFavorite: () {
                      if (favAsync.isLoading) return;
                      final target = UserTarget.series(seriesId);
                      final favNotifier = ref.read(favoritesProvider.notifier);
                      if (favAsync.value ?? false) {
                        favNotifier.remove(target);
                      } else {
                        favNotifier.add(
                          target,
                          series.title,
                          breadcrumbs: BreadcrumbRef.fromTargets(
                            breadcrumbTargets,
                          ),
                        );
                      }
                    },
                  ),
            ),
      ),
    );
  }
}
