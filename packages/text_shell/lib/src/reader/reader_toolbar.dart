import 'package:flutter/material.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

/// The reader's toolbar: the teacher whose classes play from the text,
/// Follow along, and the text size. The teacher and Follow along are shown
/// only when [series] is not empty (the chapter has aligned classes).
class ReaderToolbar extends StatelessWidget {
  const ReaderToolbar({
    super.key,
    this.series = const [],
    this.teacher,
    this.onTeacher,
    this.followAlong = false,
    this.onFollowAlong,
    required this.fontScale,
    required this.onFontScale,
    this.minScale = 0.7,
    this.maxScale = 2.0,
    this.step = 0.1,
  });

  final List<ChapterSeries> series;
  final ChapterSeries? teacher;
  final ValueChanged<ChapterSeries>? onTeacher;
  final bool followAlong;
  final ValueChanged<bool>? onFollowAlong;
  final double fontScale;
  final ValueChanged<double> onFontScale;
  final double minScale;
  final double maxScale;
  final double step;

  @override
  Widget build(BuildContext context) {
    final aligned = series.isNotEmpty;
    // Round so repeated steps do not drift (1.0 + 0.1 + 0.1 ...).
    double stepped(double d) => ((fontScale + d) * 10).roundToDouble() / 10;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          if (aligned)
            Expanded(
              child: TeacherPicker(
                series: series,
                teacher: teacher,
                onSelected: onTeacher,
              ),
            )
          else
            const Spacer(),
          if (aligned) ...[
            const SizedBox(width: 8),
            FilterChip(
              key: const ValueKey('reader-follow-along'),
              label: const Text('Follow'),
              tooltip:
                  'Follow along: highlight and scroll to the line '
                  'being discussed; tapping a line plays it',
              avatar: Icon(
                followAlong ? Icons.my_location : Icons.location_searching,
                size: 18,
              ),
              showCheckmark: false,
              selected: followAlong,
              onSelected: onFollowAlong,
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 4),
          ],
          IconButton(
            tooltip: 'Smaller text',
            icon: const Icon(Icons.text_decrease),
            onPressed: fontScale - step < minScale - 1e-9
                ? null
                : () => onFontScale(stepped(-step)),
          ),
          IconButton(
            tooltip: 'Larger text',
            icon: const Icon(Icons.text_increase),
            onPressed: fontScale + step > maxScale + 1e-9
                ? null
                : () => onFontScale(stepped(step)),
          ),
        ],
      ),
    );
  }
}

/// A compact teacher (series) selector.
class TeacherPicker extends StatelessWidget {
  const TeacherPicker({
    super.key,
    required this.series,
    this.teacher,
    this.onSelected,
  });

  final List<ChapterSeries> series;
  final ChapterSeries? teacher;
  final ValueChanged<ChapterSeries>? onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.record_voice_over_outlined,
          size: 18,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            teacher?.title ?? 'Teacher',
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge,
          ),
        ),
        if (series.length > 1) const Icon(Icons.arrow_drop_down, size: 20),
      ],
    );
    if (series.length < 2 || onSelected == null) {
      return Tooltip(
        message: 'Teacher',
        child: Padding(padding: const EdgeInsets.all(8), child: label),
      );
    }
    return PopupMenuButton<ChapterSeries>(
      key: const ValueKey('reader-teacher'),
      tooltip: 'Teacher',
      initialValue: teacher,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final s in series)
          CheckedPopupMenuItem(
            value: s,
            checked: s == teacher,
            child: Text(s.title),
          ),
      ],
      child: Padding(padding: const EdgeInsets.all(8), child: label),
    );
  }
}
