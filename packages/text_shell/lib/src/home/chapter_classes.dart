import 'package:l10n/l10n.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

/// The classes aligned to a chapter, summed up for the contents.
final class ChapterClasses {
  const ChapterClasses({required this.classes, required this.teachers});

  ChapterClasses.of(ChapterAlignments data)
    : classes = data.lectures.length,
      teachers = [for (final s in data.series) s.title];

  /// How many classes read this chapter.
  final int classes;

  /// Their teachers (series titles), in catalog order.
  final List<String> teachers;

  /// "12 classes: teacher A, teacher B", for a tooltip or screen reader.
  String description(AppLocalizations words) {
    final c = words.classCount(classes);
    return teachers.isEmpty ? c : '$c: ${teachers.join(', ')}';
  }
}
