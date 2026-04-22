import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/content_providers.dart';
import '../providers/favorites_providers.dart';
import '../providers/navigation_providers.dart';
import '../widgets/main_scaffold.dart';
import 'package:data_models/data_models.dart';

class SeriesPage extends ConsumerWidget {
  final String seriesId;
  final List<String> breadcrumbTagIds;

  const SeriesPage({
    super.key,
    required this.seriesId,
    this.breadcrumbTagIds = const [],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seriesAsync = ref.watch(seriesProvider(seriesId));
    final lecturesAsync = ref.watch(seriesLecturesProvider(seriesId));
    final favAsync = ref.watch(
      isFavoritedProvider(UserTarget.series(seriesId)),
    );
    final breadcrumbsAsync =
        breadcrumbTagIds.isNotEmpty
            ? ref.watch(breadcrumbsProvider(breadcrumbTagIds))
            : null;

    return MainScaffold(
      pageId: PageId.series,
      breadcrumbs: breadcrumbsAsync?.value ?? [],
      onBreadcrumbTapped: (index) {
        if (breadcrumbTagIds.isEmpty) return;
        final targetTagId = breadcrumbTagIds[index];
        final parentTagIds = breadcrumbTagIds.sublist(0, index);
        if (parentTagIds.isEmpty) {
          context.go('/nav/$targetTagId');
        } else {
          context.go('/nav/${parentTagIds.join("/")}/$targetTagId');
        }
      },
      body: seriesAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (series) => lecturesAsync.when(
          loading: () => const ContentLoadingIndicator(),
          error: (e, _) => ContentErrorWidget(error: e),
          data: (lectures) => SeriesScreen(
            series: series,
            lectures: lectures,
            isFavorited: favAsync.value,
            onLectureTapped: (lecture) {
              if (breadcrumbTagIds.isEmpty) {
                context.go('/lecture/${lecture.id}');
              } else {
                context.go(
                  '/nav/${breadcrumbTagIds.join("/")}/lecture/${lecture.id}',
                );
              }
            },
            onToggleFavorite: () {
              if (favAsync.isLoading) return;
              final target = UserTarget.series(seriesId);
              final favNotifier = ref.read(
                favoritesProvider.notifier,
              );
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
