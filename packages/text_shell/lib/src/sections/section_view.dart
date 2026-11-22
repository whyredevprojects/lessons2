import 'package:material_ui/material_ui.dart';

import '../text/chapter_lines.dart';
import '../text/fonts.dart';
import 'sections.dart';

/// The styles of a section's heading at the reader's text size: its
/// number, and its label (in the book's typeface).
({TextStyle number, TextStyle label}) sectionHeadingStyles(
  BuildContext context,
  double fontSize,
) {
  final theme = Theme.of(context);
  final base = (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(
    fontSize: fontSize,
    height: 1.75,
    color: theme.colorScheme.onSurface,
  );
  return (
    number: theme.textTheme.labelMedium!.copyWith(
      fontSize: fontSize * 0.62,
      color: theme.colorScheme.outline,
      fontWeight: FontWeight.w400,
    ),
    label: hebrewStyle(
      base.copyWith(
        fontSize: fontSize * 0.9,
        fontWeight: FontWeight.w700,
        height: 1.4,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

/// One flattened section with its heading: its number and label, indented
/// by depth, then its own lines (one paragraph each when there are
/// several).
class ReaderSectionView extends StatelessWidget {
  const ReaderSectionView({
    super.key,
    required this.section,
    required this.indent,
    required this.textStyle,
    required this.numberStyle,
    required this.labelStyle,
    required this.lineBuilder,
  });

  final ReaderSection section;
  final double indent;
  final TextStyle textStyle;
  final TextStyle numberStyle;
  final TextStyle labelStyle;
  final Widget Function(ReaderLine line) lineBuilder;

  @override
  Widget build(BuildContext context) {
    final gap = (textStyle.fontSize ?? 20) * 0.45;
    final label = section.label;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: indent * (section.depth - 1),
        top: section.labelOnly ? gap * 2 : gap * 1.6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A heading for screen readers only when it has a label: a bare
          // number heads a line, not a section.
          Semantics(
            header: label != null,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: section.number, style: numberStyle),
                  if (label != null)
                    TextSpan(text: '  $label', style: labelStyle),
                ],
              ),
            ),
          ),
          for (final (i, line) in section.lines.indexed)
            Padding(
              padding: EdgeInsets.only(
                top: i == 0
                    ? gap * 0.4
                    : (section.isParagraphs ? gap * 0.6 : 0),
              ),
              child: lineBuilder(line),
            ),
        ],
      ),
    );
  }
}
