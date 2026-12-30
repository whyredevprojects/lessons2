import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

// The chapter's lines as every layout and the core see them: display text,
// and the reading order (the format's own walk). Section structure (numbers,
// headings, indents) is a layout's business, not the core's.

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

final _digits = RegExp(r'\d+');
final _spaces = RegExp(r'\s+');

/// A line's display text: footnote digit runs stripped (the site's
/// `replaceRE \d+`), whitespace runs collapsed, trimmed.
String cleanLineText(String text) =>
    text.replaceAll(_digits, '').replaceAll(_spaces, ' ').trim();

/// Where [offset] in a line's [text] is in its display text
/// ([cleanLineText]).
int cleanLineOffset(String text, int offset) {
  final before = text
      .substring(0, offset)
      .replaceAll(_digits, '')
      .replaceAll(_spaces, ' ')
      .trimLeft()
      .length;
  final all = cleanLineText(text).length;
  return before < all ? before : all;
}

/// [text] as the site shows it ([cleanLineText]); cut at a word boundary to
/// about [maxChars] characters (with an ellipsis) when longer.
String readableSnippet(String text, {int? maxChars}) {
  final clean = cleanLineText(text);
  if (maxChars == null || clean.length <= maxChars) return clean;
  final cut = clean.lastIndexOf(' ', maxChars);
  return '${clean.substring(0, cut > 0 ? cut : maxChars)}…';
}

/// One node of a chapter's tree that has lines of its own or a label: its
/// own [lines] (child nodes follow it in [chapterParagraphs]), and its
/// label, for screen readers only ([semanticLabel]; a layout that shows
/// headings draws its own).
final class TextGroup {
  const TextGroup({this.semanticLabel, required this.lines});

  final String? semanticLabel;
  final List<ReaderLine> lines;
}

/// [chapter]'s nodes in reading order, each with its own lines: a node's
/// own lines, then its child nodes'. A node with neither lines nor a label
/// is left out (its children are not). Every line of the chapter is in
/// exactly one group, so the lines in order are the reader's line order.
///
/// Computed once per chapter (the reader and its layout both ask on every
/// build).
List<TextGroup> chapterParagraphs(Chapter chapter) =>
    _paragraphs[chapter] ??= List.unmodifiable(_walk(chapter));

final _paragraphs = Expando<List<TextGroup>>('chapterParagraphs');

List<TextGroup> _walk(Chapter chapter) {
  final out = <TextGroup>[];
  void walk(Iterable<TextNode> nodes) {
    for (final node in nodes) {
      final lines = [
        for (final c in node.children)
          if (c is TextLine) ReaderLine(c.id, cleanLineText(c.text)),
      ];
      final label = node.label?.trim();
      final hasLabel = label != null && label.isNotEmpty;
      if (lines.isNotEmpty || hasLabel) {
        out.add(
          TextGroup(semanticLabel: hasLabel ? label : null, lines: lines),
        );
      }
      walk(node.children.whereType<TextNode>());
    }
  }

  walk(chapter);
  return out;
}

/// Every line of [chapter] in reading order: id → display text.
Map<String, String> chapterLineTexts(Chapter chapter) => {
  for (final g in chapterParagraphs(chapter))
    for (final l in g.lines) l.id: l.text,
};
