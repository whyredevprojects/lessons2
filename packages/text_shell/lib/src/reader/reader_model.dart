import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

/// A line as the reader shows it: its stable id and its display text.
final class ReaderLine {
  const ReaderLine(this.id, this.text);

  final String id;

  /// The line's text with footnote digit markers stripped (see
  /// [cleanLineText]).
  final String text;

  @override
  bool operator ==(Object other) =>
      other is ReaderLine && other.id == id && other.text == text;

  @override
  int get hashCode => Object.hash(id, text);

  @override
  String toString() => 'ReaderLine($id, $text)';
}

/// One section of a chapter, flattened out of the section tree the way the
/// site renders it: a hierarchical [number] (`1`, `1.2`, `1.2.3`), an
/// optional [label], its nesting [depth] (1 for top-level sections) and its
/// own [lines] (the lines directly under it; child sections follow it in the
/// flattened list).
final class ReaderSection {
  const ReaderSection({
    required this.number,
    required this.depth,
    required this.lines,
    this.label,
  });

  final String number;
  final int depth;
  final String? label;
  final List<ReaderLine> lines;

  /// A heading without text of its own (its child sections carry the text).
  bool get labelOnly => lines.isEmpty;

  /// Several lines render as one paragraph each; a single line renders
  /// inline with the section.
  bool get isParagraphs => lines.length > 1;
}

final _digits = RegExp(r'\d+');
final _spaces = RegExp(r'\s+');

/// A line's display text: footnote digit runs stripped (the site's
/// `replaceRE \d+`), whitespace runs collapsed, trimmed.
String cleanLineText(String text) =>
    text.replaceAll(_digits, '').replaceAll(_spaces, ' ').trim();

/// Flattens [chapter]'s section tree into display order (the site's
/// Transformation Rules): every section is numbered among its sibling
/// sections; a section is listed when it has lines of its own or a label
/// (label only); sections without either are skipped, but still numbered,
/// and their children are listed.
List<ReaderSection> flattenChapter(Chapter chapter) {
  final out = <ReaderSection>[];
  void walk(Iterable<TextNode> nodes, int depth, String prefix) {
    var i = 0;
    for (final node in nodes) {
      i++;
      final number = prefix.isEmpty ? '$i' : '$prefix.$i';
      final lines = [
        for (final c in node.children)
          if (c is TextLine) ReaderLine(c.id, cleanLineText(c.text)),
      ];
      final label = node.label?.trim();
      final hasLabel = label != null && label.isNotEmpty;
      if (lines.isNotEmpty || hasLabel) {
        out.add(
          ReaderSection(
            number: number,
            depth: depth,
            label: hasLabel ? label : null,
            lines: lines,
          ),
        );
      }
      walk(node.children.whereType<TextNode>(), depth + 1, number);
    }
  }

  walk(chapter, 1, '');
  return out;
}

/// A chapter's alignment index prepared for the reader: which lines can
/// play, and each class's follow-along spans, computed once per class.
class ChapterFollowIndex {
  ChapterFollowIndex(this.data)
    : playableLines = {
        for (final l in data.lines)
          if (l.refs.isNotEmpty) l.lineId,
      };

  final ChapterAlignments data;

  /// Lines some class reads (they get a play affordance).
  final Set<String> playableLines;

  final _spans = <int, List<Span>>{};

  /// The follow-along spans of the class at [lecture] (an index into
  /// [ChapterAlignments.lectures]), computed on first use.
  List<Span> spansOf(int lecture) =>
      _spans[lecture] ??= data.lectureSpans(lecture);

  /// The spans of [lectureId], or null when that class does not read this
  /// chapter.
  List<Span>? spansFor(String? lectureId) {
    if (lectureId == null) return null;
    final i = data.lectureIndex(lectureId);
    return i == null ? null : spansOf(i);
  }

  /// This chapter's entry for [lectureId], or null when it does not read
  /// this chapter.
  ChapterAlignmentsLecture? lecture(String? lectureId) {
    if (lectureId == null) return null;
    final i = data.lectureIndex(lectureId);
    return i == null ? null : data.lectures[i];
  }

  /// The span (current line ids) of [lectureId] at [position], or null when
  /// that class does not read this chapter or no line is current then.
  Span? currentSpan(String? lectureId, Duration position) {
    final spans = spansFor(lectureId);
    return spans == null ? null : spanAt(spans, secondsOf(position));
  }
}

/// [d] in (fractional) seconds, the unit of the alignment data.
double secondsOf(Duration d) =>
    d.inMicroseconds / Duration.microsecondsPerSecond;

/// Remembers when the reader last scrolled by hand, so follow along does not
/// pull the text away while they are looking elsewhere (the site's 5 s rule).
class ScrollQuiet {
  ScrollQuiet({this.window = const Duration(seconds: 5)});

  final Duration window;
  DateTime? _last;

  void userScrolled(DateTime now) => _last = now;

  /// True when the reader has not scrolled within [window] before [now].
  bool isQuiet(DateTime now) =>
      _last == null || now.difference(_last!) >= window;
}
