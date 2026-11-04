import 'package:flutter/material.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

/// The reader's class list, opened from the class picker: tap a class to
/// choose it (it plays every line it reads). [trailingFor] adds a control
/// to each row (its download button), which acts on its own and never
/// chooses the class; [header] sits above the list (downloading the
/// teacher's classes on the chapter).
class ClassSheet extends StatelessWidget {
  const ClassSheet({
    super.key,
    required this.classes,
    this.selectedId,
    required this.onSelect,
    this.title,
    this.header,
    this.trailingFor,
  });

  final List<ChapterAlignmentsLecture> classes;
  final String? selectedId;
  final ValueChanged<ChapterAlignmentsLecture> onSelect;

  /// E.g. the teacher's name.
  final String? title;
  final Widget? header;
  final Widget Function(ChapterAlignmentsLecture)? trailingFor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(title ?? 'Classes', style: theme.textTheme.titleMedium),
          ),
          if (header != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: header,
            ),
            const Divider(height: 1),
          ],
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 8),
              children: [
                for (final c in classes)
                  ListTile(
                    key: ValueKey('reader-class-${c.id}'),
                    contentPadding: const EdgeInsetsDirectional.only(
                      start: 16,
                      end: 12,
                    ),
                    selected: c.id == selectedId,
                    leading: Icon(
                      c.id == selectedId
                          ? Icons.check
                          : Icons.headphones_outlined,
                    ),
                    title: Text(c.title),
                    subtitle: _length(c.durationSeconds) == null
                        ? null
                        : Text(_length(c.durationSeconds)!),
                    trailing: trailingFor?.call(c),
                    onTap: () => onSelect(c),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String? _length(double? seconds) {
  if (seconds == null || seconds <= 0) return null;
  final minutes = (seconds / 60).round();
  if (minutes < 60) return '$minutes min';
  final h = minutes ~/ 60, m = minutes % 60;
  return m == 0 ? '$h h' : '$h h $m min';
}
