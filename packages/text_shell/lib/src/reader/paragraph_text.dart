import 'package:material_ui/material_ui.dart';

import '../plugin/text_extension.dart';
import '../text/chapter_lines.dart';

/// A [TextGroup] as plain paragraphs: one paragraph per line, the group's
/// label kept for screen readers only (an invisible heading). The plain
/// layout's building block, and any layout's for text without headings.
class ParagraphText extends StatelessWidget {
  const ParagraphText({super.key, required this.group, required this.scope});

  final TextGroup group;
  final ReaderTextScope scope;

  @override
  Widget build(BuildContext context) {
    final gap = (scope.textStyle.fontSize ?? 20) * 0.45;
    final label = group.semanticLabel;
    return Padding(
      padding: EdgeInsets.only(top: group.lines.isEmpty ? 0 : gap * 0.6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null)
            Semantics(header: true, label: label, child: const SizedBox()),
          for (final (i, line) in group.lines.indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : gap * 0.6),
              child: scope.line(line),
            ),
        ],
      ),
    );
  }
}
