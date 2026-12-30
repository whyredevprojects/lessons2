import 'package:collection/collection.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:ui/ui.dart' show formatLength;

import '../providers/text_providers.dart' show SeriesLabel;
import 'shiur.dart';

/// The list of the shiurim on a chapter, never of their recordings: a row for
/// each teacher, which opens to the times they taught it when there are
/// several.
class ShiurSheet extends StatelessWidget {
  const ShiurSheet({
    super.key,
    required this.shiurim,
    required this.labelOf,
    required this.title,
    this.selectedId,
    required this.onSelect,
  });

  final List<Shiur> shiurim;
  final SeriesLabel Function(Shiur) labelOf;
  final String title;
  final String? selectedId;
  final ValueChanged<ChapterSeries> onSelect;

  /// Those of one teacher together: any that stand apart, then the chosen
  /// one's, then the others as the data has them.
  List<(SeriesLabel, List<Shiur>)> get _teachers {
    final by = <String, List<Shiur>>{};
    for (final s in shiurim) {
      (by[labelOf(s).teacher] ??= []).add(s);
    }
    final all = [
      for (final l in by.values)
        (
          labelOf(l.first),
          l.indexed
              .sorted((a, b) {
                final order = labelOf(a.$2).order
                    .compareTo(labelOf(b.$2).order);
                return order != 0 ? order : a.$1.compareTo(b.$1);
              })
              .map((e) => e.$2)
              .toList(),
        ),
    ];
    int rank((SeriesLabel, List<Shiur>) t) => t.$1.apart
        ? 0
        : t.$2.any((s) => s.series.id == selectedId)
        ? 1
        : 2;
    return [for (var at = 0; at < 3; at++) ...all.where((t) => rank(t) == at)];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final words = context.l10n;
    final teachers = _teachers;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(title, style: theme.textTheme.titleMedium),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                children: [
                  for (final (label, list) in teachers)
                    if (list.length == 1)
                      _tile(context, list.single, label.teacher)
                    else
                      ExpansionTile(
                        key: ValueKey('reader-teacher-${label.teacher}'),
                        shape: const Border(),
                        collapsedShape: const Border(),
                        title: Text(label.teacher),
                        subtitle: Text(words.shiurCount(list.length)),
                        initiallyExpanded:
                            teachers.length == 1 ||
                            list.any((s) => s.series.id == selectedId),
                        children: [
                          for (final s in list)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 16,
                              ),
                              child: _tile(
                                context,
                                s,
                                labelOf(s).round ?? s.series.title,
                              ),
                            ),
                        ],
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, Shiur s, String name) {
    final words = context.l10n;
    final selected = s.series.id == selectedId;
    return ListTile(
      key: ValueKey('reader-shiur-${s.series.id}'),
      selected: selected,
      title: Text(name),
      subtitle: Text(
        [
          words.partsOnChapter(s.parts.length),
          if (s.seconds > 0) formatLength(words, s.seconds),
          ?labelOf(s).detail,
          if (!s.whole) words.notWholeText,
        ].join(' · '),
      ),
      trailing: selected ? const Icon(Icons.check) : null,
      onTap: () => onSelect(s.series),
    );
  }
}
