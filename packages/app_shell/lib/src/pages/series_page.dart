import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui/ui.dart';
import 'package:app_core/app_core.dart';

import '../router/navigation_utils.dart';
import '../widgets/download_actions.dart';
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
    final downloads = ref.watch(downloadsSupportedProvider);
    final downloadIndex =
        downloads ? ref.watch(downloadIndexProvider) : const <String, Never>{};

    return PageScaffold(
      pageId: PageId.series,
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
                    header:
                        downloads && lectures.isNotEmpty
                            ? GroupDownloadBar(
                              title:
                                  lectures.length == 1
                                      ? '1 class in this series'
                                      : '${lectures.length} classes in this series',
                              items: downloadItemsOf(lectures),
                              lectureFor:
                                  (id) async =>
                                      lectures
                                          .where((l) => l.id == id)
                                          .firstOrNull,
                            )
                            : null,
                    downloadStatusOf:
                        (lecture) => downloadMarkOf(downloadIndex[lecture.id]),
                    onLectureTapped:
                        (lecture) => navigateToTarget(
                          context,
                          UserTarget.lecture(lecture.id),
                        ),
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
