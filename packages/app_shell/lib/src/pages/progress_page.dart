import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui/ui.dart';

import '../providers/infrastructure_providers.dart';
import '../providers/progress_providers.dart';
import '../router/navigation_utils.dart';
import '../widgets/main_scaffold.dart';

class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(progressSummaryProvider);
    final tagsAsync = ref.watch(progressTrackedTagsProvider);

    return PageScaffold(
      pageId: PageId.progress,
      body: tagsAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (tags) {
          if (summaryAsync.isLoading) return const ContentLoadingIndicator();
          if (summaryAsync.hasError) {
            return ContentErrorWidget(error: summaryAsync.error!);
          }

          final tagProgressAsyncList =
              tags.map((t) => ref.watch(tagProgressProvider(t.id))).toList();
          final nextUpAsyncList =
              tags
                  .map((t) => ref.watch(nextUpLectureForTagProvider(t.id)))
                  .toList();

          final anyLoading =
              tagProgressAsyncList.any((a) => a.isLoading) ||
              nextUpAsyncList.any((a) => a.isLoading);
          if (anyLoading) return const ContentLoadingIndicator();

          final blocks = <TagProgressBlock>[];
          for (var i = 0; i < tags.length; i++) {
            final tag = tags[i];
            final stats = tagProgressAsyncList[i].value;
            final nextUp = nextUpAsyncList[i].value;
            if (stats == null) continue;
            blocks.add(TagProgressBlock(
              tagId: tag.id,
              tagTitle: tag.title,
              totalLectures: stats.totalLectures,
              completedCount: stats.completedCount,
              percent: stats.percent,
              totalListened: stats.totalListened,
              nextUpLecture: nextUp,
            ));
          }

          final summary = summaryAsync.value!;

          return ProgressScreen(
            totalCompleted: summary.totalCompleted,
            totalListened: summary.totalListened,
            blocks: blocks,
            onResetTag: (tagId) => _confirmReset(context, ref, tagId),
            onTapNextUp: (lectureId) =>
                navigateToTarget(context, UserTarget.lecture(lectureId)),
          );
        },
      ),
    );
  }

  Future<void> _confirmReset(
    BuildContext context,
    WidgetRef ref,
    String tagId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
          'This will mark all lectures in this module as not completed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final lectureIds =
        await ref.read(lectureIdsUnderTagProvider(tagId).future);
    ref.read(userStateDataSourceProvider).resetCompletions(lectureIds);
  }
}
