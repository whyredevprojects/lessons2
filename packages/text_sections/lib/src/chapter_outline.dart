import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell_plugin.dart';

import 'sections.dart';

/// A labelled section of a chapter, for the contents. The contents always
/// show labels: hiding section headings is a reading preference only.
final class OutlineSection {
  const OutlineSection({
    required this.number,
    required this.label,
    this.firstLineId,
  });

  /// Hierarchical number (`1`, `2.1`, `2.1.3`), counted as the site counts
  /// it: every section among its siblings, labelled or not, so the numbers
  /// match the reader's and the website's.
  final String number;

  /// The section's label (Hebrew).
  final String label;

  /// Where the section's text starts: its first line, or, for a section with
  /// no lines of its own or below it, the next line in the chapter. Null only
  /// when nothing follows.
  final String? firstLineId;

  /// Nesting level: 0 for a top-level section.
  int get depth => '.'.allMatches(number).length;

  @override
  bool operator ==(Object other) =>
      other is OutlineSection &&
      other.number == number &&
      other.label == label &&
      other.firstLineId == firstLineId;

  @override
  int get hashCode => Object.hash(number, label, firstLineId);

  @override
  String toString() => 'OutlineSection($number, $label, $firstLineId)';
}

/// A chapter's contents by its sections: its labelled sections in order,
/// and, per line, the innermost labelled section around it.
final class ChapterOutline implements ChapterContents {
  ChapterOutline._(this.sections, this._sectionOfLine);

  /// Built from the shared layout ([flattenChapter]), so the numbers are the
  /// reader's.
  factory ChapterOutline.of(Chapter chapter) {
    final flat = flattenChapter(chapter);
    final labelled = <({String number, String label})>[];
    final sectionOfLine = <String, int>{};
    final firstLine = <int, String>{};
    final pending = <int>[];
    // Innermost labelled section around a section: the last labelled one
    // whose number is the section's own or an ancestor's.
    int? labelledAround(String number) {
      for (var i = labelled.length - 1; i >= 0; i--) {
        final n = labelled[i].number;
        if (number == n || number.startsWith('$n.')) return i;
      }
      return null;
    }

    for (final section in flat) {
      if (section.label != null) {
        labelled.add((number: section.number, label: section.label!));
        pending.add(labelled.length - 1);
      }
      final around = labelledAround(section.number);
      for (final line in section.lines) {
        if (around != null) sectionOfLine[line.id] = around;
        for (final i in pending) {
          firstLine[i] = line.id;
        }
        pending.clear();
      }
    }
    return ChapterOutline._(
      List.unmodifiable([
        for (final (i, s) in labelled.indexed)
          OutlineSection(
            number: s.number,
            label: s.label,
            firstLineId: firstLine[i],
          ),
      ]),
      sectionOfLine,
    );
  }

  /// Labelled sections, in document order.
  final List<OutlineSection> sections;

  final Map<String, int> _sectionOfLine;

  /// The innermost labelled section containing [lineId], or null when the
  /// line is under no label (or not in this chapter).
  OutlineSection? sectionAt(String lineId) {
    final i = _sectionOfLine[lineId];
    return i == null ? null : sections[i];
  }

  /// The top-level labels, for a one-line summary of the chapter.
  Iterable<String> get topLabels =>
      sections.where((s) => s.depth == 0).map((s) => s.label);

  // As contents: an entry per labelled section, marked with its number.

  @override
  late final List<ContentsEntry> entries = List.unmodifiable(
    sections.map(_entry),
  );

  /// The top-level labels joined, or null when there are none (the
  /// contents show the opening words then).
  @override
  String? get summary {
    final labels = topLabels.toList();
    return labels.isEmpty ? null : labels.join(' · ');
  }

  @override
  ContentsEntry? entryAt(String lineId) {
    final i = _sectionOfLine[lineId];
    return i == null ? null : entries[i];
  }

  static ContentsEntry _entry(OutlineSection s) => ContentsEntry(
    marker: s.number,
    title: s.label,
    depth: s.depth,
    lineId: s.firstLineId,
  );
}
