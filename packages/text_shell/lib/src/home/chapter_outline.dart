import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import '../text/chapter_layout.dart';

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

/// What the contents need from a chapter: its labelled sections in order,
/// and, per line, its text and the innermost labelled section around it.
final class ChapterOutline {
  ChapterOutline._(this.sections, this._lines, this._sectionOfLine);

  /// Built from the shared layout ([flattenChapter]), so the numbers are the
  /// reader's.
  factory ChapterOutline.of(Chapter chapter) {
    final flat = flattenChapter(chapter);
    final labelled = <({String number, String label})>[];
    final lines = <String, String>{};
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
        lines[line.id] = line.text;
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
      lines,
      sectionOfLine,
    );
  }

  /// Labelled sections, in document order.
  final List<OutlineSection> sections;

  final Map<String, String> _lines;
  final Map<String, int> _sectionOfLine;

  /// The chapter's first line, or null for an empty chapter.
  String? get firstLineId => _lines.keys.firstOrNull;

  /// A line's display text ([cleanLineText]), or null when [lineId] is not
  /// in this chapter.
  String? lineText(String lineId) => _lines[lineId];

  /// The innermost labelled section containing [lineId], or null when the
  /// line is under no label (or not in this chapter).
  OutlineSection? sectionAt(String lineId) {
    final i = _sectionOfLine[lineId];
    return i == null ? null : sections[i];
  }

  /// The top-level labels, for a one-line summary of the chapter.
  Iterable<String> get topLabels =>
      sections.where((s) => s.depth == 0).map((s) => s.label);
}

/// [text] as the site shows it: footnote digit markers stripped, whitespace
/// collapsed; cut at a word boundary to about [maxChars] characters (with an
/// ellipsis) when longer.
String readableSnippet(String text, {int? maxChars}) {
  final clean = cleanLineText(text);
  if (maxChars == null || clean.length <= maxChars) return clean;
  final cut = clean.lastIndexOf(' ', maxChars);
  return '${clean.substring(0, cut > 0 ? cut : maxChars)}…';
}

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
  String get description {
    final c = classes == 1 ? '1 class' : '$classes classes';
    return teachers.isEmpty ? c : '$c: ${teachers.join(', ')}';
  }
}
