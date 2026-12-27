import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui/ui.dart';
import 'package:app_core/app_core.dart';
import 'package:l10n/l10n.dart';

import '../router/navigation_utils.dart';
import '../widgets/download_actions.dart';
import '../widgets/main_scaffold.dart';
import '../widgets/page_actions.dart';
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
    final isExtraContent =
        ref
            .watch(isEffectivelyExtraProvider(UserTarget.series(seriesId)))
            .value ??
        false;
    final playingInExtra =
        ref
            .watch(playingInsideExtraOfProvider(UserTarget.series(seriesId)))
            .value !=
        null;
    final completed =
        ref.watch(completedLectureIdsProvider).value ?? const <String>{};
    final downloadIndex = downloads
        ? ref.watch(downloadIndexProvider)
        : const <String, Never>{};

    return PageScaffold(
      pageId: PageId.series,
      body: seriesAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(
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
        data: (series) => lecturesAsync.when(
          loading: () => const ContentLoadingIndicator(),
          error: (e, _) => ContentErrorWidget(
            error: e,
            onRetry: () => ref.invalidate(seriesLecturesProvider(seriesId)),
          ),
          data: (lectures) => Picking(
            actions: pickActions(
              context,
              ref,
              page: UserTarget.series(seriesId),
              order: [for (final l in lectures) UserTarget.lecture(l.id)],
            ),
            builder: (context, picks) => SeriesScreen(
              series: series,
              picks: picks,
              isCompleted: (lecture) => completed.contains(lecture.id),
              lectures: lectures,
              isFavorited: favAsync.value,
              notice: isExtraContent ? const ExtraContentNotice() : null,
              moreInitiallyExpanded: playingInExtra,
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PageActions(page: UserTarget.series(seriesId), picks: picks),
                  if (downloads)
                    ?_seriesDownloadBar(
                      context.l10n,
                      lectures,
                      isExtraContent: isExtraContent,
                    ),
                ],
              ),
              downloadStatusOf: (lecture) =>
                  downloadMarkOf(downloadIndex[lecture.id]),
              onLectureTapped: (lecture) =>
                  navigateToTarget(context, UserTarget.lecture(lecture.id)),
              onPlayLectureTapped: (lecture) =>
                  openAndPlayLecture(context, ref, lecture, seriesId: seriesId),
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
      ),
    );
  }
}

/// The bar that downloads a series' classes, or null when it has none.
/// Those behind "More" are left out, and the bar says so, unless the
/// series is itself extra content (then nothing in it is extra relative
/// to it).
Widget? _seriesDownloadBar(
  AppLocalizations words,
  List<Lecture> lectures, {
  required bool isExtraContent,
}) {
  final listed = isExtraContent
      ? lectures
      : [
          for (final l in lectures)
            if (!l.extra) l,
        ];
  if (listed.isEmpty) return null;
  return GroupDownloadBar(
    title: words.classesInSeries(listed.length),
    items: downloadItemsOf(listed),
    lectureFor: (id) async => listed.where((l) => l.id == id).firstOrNull,
    caveat: listed.length < lectures.length ? words.caveatMore : null,
  );
}
