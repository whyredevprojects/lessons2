import 'package:data_models/data_models.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/responsive_utils.dart';

/// All data needed to render one module card on the progress dashboard.
class TagProgressBlock {
  final String tagId;
  final String tagTitle;
  final int totalLectures;
  final int completedCount;
  final double percent;
  final Duration totalCompletedLength;

  /// Non-null when the provider for this tag errored; renders an error card.
  final String? error;

  /// First uncompleted lecture under this tag; null when all done or unknown.
  final Lecture? nextUpLecture;

  const TagProgressBlock({
    required this.tagId,
    required this.tagTitle,
    required this.totalLectures,
    required this.completedCount,
    required this.percent,
    required this.totalCompletedLength,
    this.error,
    this.nextUpLecture,
  });
}

class ProgressScreen extends StatelessWidget {
  final int totalCompleted;
  final Duration totalCompletedLength;
  final List<TagProgressBlock> blocks;
  final void Function(String tagId) onResetTag;
  final void Function(String lectureId) onTapNextUp;

  const ProgressScreen({
    super.key,
    required this.totalCompleted,
    required this.totalCompletedLength,
    required this.blocks,
    required this.onResetTag,
    required this.onTapNextUp,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return ContentConstraint(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.myProgress, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          Row(
            children: [
              _StatCard(
                label: l10n.completed,
                value: '$totalCompleted',
                subtitle: l10n.lecturesUnit(totalCompleted),
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: l10n.totalLength,
                value: _fmtDuration(l10n, totalCompletedLength),
                subtitle: l10n.completedUnit,
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (blocks.isEmpty)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.nothingInProgress,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.nothingInProgressDetail,
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else ...[
            Text(l10n.modules, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            ...blocks.map(
              (block) => _TagCard(
                block: block,
                onReset: () => onResetTag(block.tagId),
                onTapNextUp: block.nextUpLecture != null
                    ? () => onTapNextUp(block.nextUpLecture!.id)
                    : null,
                nextUpTitle: block.nextUpLecture?.title,
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _fmtDuration(AppLocalizations l10n, Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0 && m > 0) return l10n.hoursMinutesShort(h, m);
    if (h > 0) return l10n.hoursShort(h);
    return l10n.minutesShort(m);
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;

  const _StatCard({
    required this.label,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelSmall),
              const SizedBox(height: 4),
              Text(value, style: theme.textTheme.headlineMedium),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _TagCard extends StatelessWidget {
  final TagProgressBlock block;
  final VoidCallback onReset;
  final VoidCallback? onTapNextUp;
  final String? nextUpTitle;

  const _TagCard({
    required this.block,
    required this.onReset,
    this.onTapNextUp,
    this.nextUpTitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (block.error != null) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(block.tagTitle, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(
                block.error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final pct = (block.percent * 100).round();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    block.tagTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                TextButton(
                  onPressed: onReset,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(context.l10n.reset),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: block.percent.clamp(0.0, 1.0)),
            const SizedBox(height: 4),
            Text(
              context.l10n.progressOf(
                block.completedCount,
                block.totalLectures,
                pct,
              ),
              style: theme.textTheme.bodySmall,
            ),
            if (onTapNextUp != null && nextUpTitle != null) ...[
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: onTapNextUp,
                icon: const Icon(Icons.play_arrow, size: 16),
                label: Text(
                  context.l10n.nextUp(nextUpTitle!),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
