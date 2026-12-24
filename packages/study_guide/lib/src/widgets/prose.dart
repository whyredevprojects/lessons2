import 'package:material_ui/material_ui.dart';

import '../model/inline_markdown.dart';

/// [runs] as text spans over the inherited style: bold and italic from the
/// study file's Markdown.
List<InlineSpan> inlineSpans(InlineParagraph runs) => [
  for (final r in runs)
    TextSpan(
      text: r.text,
      style: r.bold || r.italic
          ? TextStyle(
              fontWeight: r.bold ? FontWeight.bold : null,
              fontStyle: r.italic ? FontStyle.italic : null,
            )
          : null,
    ),
];

/// The direction of the guide's own words [text]: a guide may be written in
/// Hebrew or Yiddish, in the app's left-to-right interface. By most of its
/// letters, since an English sentence can open with a Hebrew word.
TextDirection guideTextDirection(String text) =>
    _hebrew.allMatches(text).length > _latin.allMatches(text).length
    ? TextDirection.rtl
    : TextDirection.ltr;

final _hebrew = RegExp('[\u05D0-\u05F2]');
final _latin = RegExp('[A-Za-z]');

/// A prose field of the guide in [style], paragraph by paragraph, with
/// [lead] (a "Key point:", say) run into the first paragraph.
class Prose extends StatelessWidget {
  const Prose(this.text, {super.key, required this.style, this.lead});

  final InlineText text;
  final TextStyle style;
  final InlineSpan? lead;

  @override
  Widget build(BuildContext context) {
    final paragraphs = text.paragraphs;
    if (paragraphs.isEmpty && lead == null) return const SizedBox.shrink();
    final gap = (style.fontSize ?? 16) * 0.6;
    final direction = guideTextDirection(text.source);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, p)
            in (paragraphs.isEmpty ? [<InlineRun>[]] : paragraphs).indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
            child: Text.rich(
              TextSpan(
                children: [
                  if (i == 0 && lead != null) ...[
                    lead!,
                    const TextSpan(text: ' '),
                  ],
                  ...inlineSpans(p),
                ],
              ),
              style: style,
              textDirection: direction,
            ),
          ),
      ],
    );
  }
}
