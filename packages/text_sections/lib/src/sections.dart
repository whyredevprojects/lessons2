import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell_plugin.dart';

// The book's section structure, shared by the sectioned reader and its
// contents so section numbers agree everywhere (and with the website's
// rendering rules). A chapter of unlabelled lines flattens to unlabelled
// sections, numbered all the same.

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

/// Whether any section of [chapter] has a label (by [flattenChapter]'s rule:
/// trimmed, empty ones don't count). Stops at the first.
bool chapterHasLabels(Chapter chapter) {
  bool any(Iterable<TextNode> nodes) => nodes.any(
    (n) =>
        (n.label?.trim().isNotEmpty ?? false) ||
        any(n.children.whereType<TextNode>()),
  );
  return any(chapter);
}
