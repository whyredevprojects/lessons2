import 'package:material_ui/material_ui.dart';

import '../reader/paragraph_text.dart';
import '../text/chapter_lines.dart';
import 'text_extension.dart';

/// The core's layout: the chapter as plain paragraphs ([ParagraphText]), in
/// reading order; no headings, numbers or indents, and nothing in the
/// contents but each chapter's opening words.
class PlainTextLayout extends TextLayout {
  const PlainTextLayout();

  @override
  String get id => 'plain';

  @override
  Widget buildText(BuildContext context, ReaderTextScope scope) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final g in chapterParagraphs(scope.chapter))
        ParagraphText(group: g, scope: scope),
    ],
  );
}
