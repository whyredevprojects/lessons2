import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

/// A labelled section of a chapter, for the contents.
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

  factory ChapterOutline.of(Chapter chapter) {
    final sections = <OutlineSection>[];
    final lines = <String, String>{};
    final sectionOfLine = <String, int>{};
    // Sections still waiting for their first line (label-only ones get the
    // next line in document order).
    final pending = <int>[];
    final firstLine = <int, String>{};

    void walk(List<TextNodeChild> nodes, String prefix, int? labelled) {
      var n = 0;
      for (final node in nodes) {
        switch (node) {
          case TextLine():
            lines[node.id] = node.text;
            if (labelled != null) sectionOfLine[node.id] = labelled;
            for (final i in pending) {
              firstLine[i] = node.id;
            }
            pending.clear();
          case TextNode():
            n++;
            final number = prefix.isEmpty ? '$n' : '$prefix.$n';
            var inner = labelled;
            final label = node.label?.trim();
            if (label != null && label.isNotEmpty) {
              inner = sections.length;
              sections.add(OutlineSection(number: number, label: label));
              pending.add(inner);
            }
            walk(node.children, number, inner);
        }
      }
    }

    walk(chapter, '', null);
    return ChapterOutline._(
      List.unmodifiable([
        for (final (i, s) in sections.indexed)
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

  /// A line's raw text, or null when [lineId] is not in this chapter.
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

final _footnoteDigits = RegExp(r'\d+');
final _spaces = RegExp(r'\s+');

/// [text] as the site shows it: footnote digit markers stripped, whitespace
/// collapsed; cut at a word boundary to about [maxChars] characters (with an
/// ellipsis) when longer.
String readableSnippet(String text, {int? maxChars}) {
  final clean = text
      .replaceAll(_footnoteDigits, '')
      .replaceAll(_spaces, ' ')
      .trim();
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
