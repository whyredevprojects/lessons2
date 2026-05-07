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
    final startedAsync = ref.watch(startedModuleIdsProvider);

    return PageScaffold(
      pageId: PageId.progress,
      body: tagsAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (tags) {
          if (summaryAsync.isLoading && !summaryAsync.hasValue) {
            return const ContentLoadingIndicator();
          }
          if (summaryAsync.hasError) {
            return ContentErrorWidget(error: summaryAsync.error!);
          }
          if (startedAsync.isLoading && !startedAsync.hasValue) {
            return const ContentLoadingIndicator();
          }
          if (startedAsync.hasError) {
            return ContentErrorWidget(error: startedAsync.error!);
          }

          final startedIds = startedAsync.value!;
          final startedTags =
              tags.where((t) => startedIds.contains(t.id)).toList();

          final tagProgressAsyncList =
              startedTags
                  .map((t) => ref.watch(tagProgressProvider(t.id)))
                  .toList();
          final nextUpAsyncList =
              startedTags
                  .map((t) => ref.watch(nextUpLectureForTagProvider(t.id)))
                  .toList();

          final anyLoading =
              tagProgressAsyncList.any((a) => a.isLoading && !a.hasValue) ||
              nextUpAsyncList.any((a) => a.isLoading && !a.hasValue);
          if (anyLoading) return const ContentLoadingIndicator();

          final blocks = <TagProgressBlock>[];
          for (var i = 0; i < startedTags.length; i++) {
            final tag = startedTags[i];
            final tagProgressAsync = tagProgressAsyncList[i];
            if (tagProgressAsync.hasError) {
              blocks.add(
                TagProgressBlock(
                  tagId: tag.id,
                  tagTitle: tag.title,
                  totalLectures: 0,
                  completedCount: 0,
                  percent: 0,
                  totalCompletedLength: Duration.zero,
                  error: tagProgressAsync.error.toString(),
                ),
              );
            } else {
              final stats = tagProgressAsync.value!;
              blocks.add(
                TagProgressBlock(
                  tagId: tag.id,
                  tagTitle: tag.title,
                  totalLectures: stats.totalLectures,
                  completedCount: stats.completedCount,
                  percent: stats.percent,
                  totalCompletedLength: stats.totalCompletedLength,
                  nextUpLecture: nextUpAsyncList[i].value,
                ),
              );
            }
          }

          final summary = summaryAsync.value!;

          return ProgressScreen(
            totalCompleted: summary.totalCompleted,
            totalCompletedLength: summary.totalCompletedLength,
            blocks: blocks,
            onResetTag: (tagId) => _confirmReset(context, ref, tagId),
            onTapNextUp:
                (lectureId) =>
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
      builder:
          (ctx) => AlertDialog(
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
    if (!context.mounted) return;
    if (confirmed != true) return;
    final lectureIds = await ref.read(lectureIdsUnderTagProvider(tagId).future);
    if (!context.mounted) return;
    try {
      await ref.read(userStateDataSourceProvider).resetCompletions(lectureIds);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Reset failed: $e')));
    }
  }
}
