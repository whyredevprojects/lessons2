import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:ui/ui.dart';

import '../providers/text_providers.dart' show ClassPart;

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
    this.parts = const {},
    this.unfollowed = const {},
  });

  final List<ChapterAlignmentsLecture> classes;
  final String? selectedId;
  final ValueChanged<ChapterAlignmentsLecture> onSelect;

  /// E.g. the teacher's name.
  final String? title;
  final Widget? header;
  final Widget Function(ChapterAlignmentsLecture)? trailingFor;

  /// Those that read other chapters too, by id.
  final Map<String, ClassPart> parts;

  /// Those the text can't follow along with, by id; each row says so.
  final Set<String> unfollowed;

  bool _beside(ChapterAlignmentsLecture c) => parts[c.id]?.beside ?? false;

  String? _about(BuildContext context, ChapterAlignmentsLecture c) {
    final about = [
      if (c.durationSeconds case final seconds? when seconds > 0)
        formatLength(context.l10n, seconds),
      ?parts[c.id]?.note,
      if (unfollowed.contains(c.id)) context.l10n.noFollowAlong,
    ];
    return about.isEmpty ? null : about.join(' · ');
  }

  Widget _tile(BuildContext context, ChapterAlignmentsLecture c) => ListTile(
    key: ValueKey('reader-class-${c.id}'),
    contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 12),
    selected: c.id == selectedId,
    leading: Icon(c.id == selectedId ? Icons.check : Icons.headphones_outlined),
    title: Text(c.title),
    subtitle: switch (_about(context, c)) {
      final about? => Text(about),
      null => null,
    },
    trailing: trailingFor?.call(c),
    onTap: () => onSelect(c),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final beside = classes.where(_beside).toList();
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              title ?? context.l10n.classes,
              style: theme.textTheme.titleMedium,
            ),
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
                  if (!_beside(c)) _tile(context, c),
                if (beside.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
                    child: Semantics(
                      header: true,
                      child: Text(
                        context.l10n.classesBeside,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  for (final c in beside) _tile(context, c),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
