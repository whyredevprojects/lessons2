import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../text/fonts.dart';
import 'reader_colors.dart';
import 'reader_model.dart';

export 'reader_colors.dart' show readerAccent;

/// A chapter's text: its flattened sections, one widget per line (keyed by
/// [lineKey], so the page can scroll to, measure and highlight any line).
///
/// Pure: the page passes the data and listens to the callbacks. Lines that
/// change state ([current], [marked]) rebuild alone; the rest of the text
/// does not.
class ChapterText extends StatelessWidget {
  const ChapterText({
    super.key,
    required this.sections,
    required this.lineKey,
    required this.current,
    required this.marked,
    this.playableLines = const {},
    this.markedLines = const {},
    this.markHint = '',
    this.fontScale = 1.0,
    this.showHeadings = true,
    this.onPlayLine,
    this.onTapLine,
  });

  final List<ReaderSection> sections;

  /// The key of each line's widget.
  final Key Function(String lineId) lineKey;

  /// The lines under discussion (follow along).
  final ValueListenable<Set<String>> current;

  /// A line briefly marked (opened at it).
  final ValueListenable<String?> marked;

  /// Lines that get a play button.
  final Set<String> playableLines;

  /// Playable lines that play another teacher than the reader's (no class
  /// of theirs reads the line): their button is marked and says so with
  /// [markHint].
  final Set<String> markedLines;
  final String markHint;

  /// Reader text size, relative to the default.
  final double fontScale;

  /// Show the section structure: numbers, labels and nesting indents.
  /// Off, sections read as plain paragraphs; screen readers still get the
  /// labels.
  final bool showHeadings;

  /// The play button of a playable line.
  final ValueChanged<String>? onPlayLine;

  /// A tap on a playable line's text (null: the text is not tappable).
  final ValueChanged<String>? onTapLine;

  /// Hebrew text size at [fontScale] 1.
  static const baseFontSize = 21.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = baseFontSize * fontScale;
    final base = (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(
      fontSize: size,
      height: 1.75,
      color: theme.colorScheme.onSurface,
    );
    final textStyle = hebrewStyle(base);
    final numberStyle = theme.textTheme.labelMedium!.copyWith(
      fontSize: size * 0.62,
      color: theme.colorScheme.outline,
      fontWeight: FontWeight.w400,
    );
    final labelStyle = hebrewStyle(
      base.copyWith(
        fontSize: size * 0.9,
        fontWeight: FontWeight.w700,
        height: 1.4,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final s in sections)
            ReaderSectionView(
              section: s,
              indent: size * 0.9,
              textStyle: textStyle,
              numberStyle: numberStyle,
              labelStyle: labelStyle,
              showHeadings: showHeadings,
              lineBuilder: (line) => ReaderLineView(
                key: lineKey(line.id),
                line: line,
                style: textStyle,
                current: current,
                marked: marked,
                markHint: markedLines.contains(line.id) ? markHint : null,
                onPlay: playableLines.contains(line.id) && onPlayLine != null
                    ? () => onPlayLine!(line.id)
                    : null,
                onTap: playableLines.contains(line.id) && onTapLine != null
                    ? () => onTapLine!(line.id)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

/// One flattened section: its number and label, indented by depth, then
/// its own lines (one paragraph each when there are several). With
/// [showHeadings] off, only the lines show, as plain paragraphs.
class ReaderSectionView extends StatelessWidget {
  const ReaderSectionView({
    super.key,
    required this.section,
    required this.indent,
    required this.textStyle,
    required this.numberStyle,
    required this.labelStyle,
    required this.lineBuilder,
    this.showHeadings = true,
  });

  final ReaderSection section;
  final double indent;
  final TextStyle textStyle;
  final TextStyle numberStyle;
  final TextStyle labelStyle;
  final Widget Function(ReaderLine line) lineBuilder;

  /// Show the number, label and indent: the section structure. Hidden, a
  /// label stays for screen readers (as an invisible heading), and the
  /// lines take an ordinary paragraph gap.
  final bool showHeadings;

  @override
  Widget build(BuildContext context) {
    final gap = (textStyle.fontSize ?? 20) * 0.45;
    final label = section.label;
    final lines = [
      for (final (i, line) in section.lines.indexed)
        Padding(
          padding: EdgeInsets.only(
            top: i == 0
                ? (showHeadings ? gap * 0.4 : 0)
                : (section.isParagraphs ? gap * 0.6 : 0),
          ),
          child: lineBuilder(line),
        ),
    ];
    if (!showHeadings) {
      return Padding(
        padding: EdgeInsets.only(top: section.lines.isEmpty ? 0 : gap * 0.6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label != null)
              Semantics(header: true, label: label, child: const SizedBox()),
            ...lines,
          ],
        ),
      );
    }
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
          ...lines,
        ],
      ),
    );
  }
}

/// One line of text, with a play button when it can play. Its decoration
/// (under discussion, marked) rebuilds on its own when [current] or
/// [marked] changes for this line.
class ReaderLineView extends StatelessWidget {
  const ReaderLineView({
    super.key,
    required this.line,
    required this.style,
    required this.current,
    required this.marked,
    this.markHint,
    this.onPlay,
    this.onTap,
  });

  final ReaderLine line;

  /// Set when this line plays other than what the reader chose: the play
  /// button is marked and its tooltip says this.
  final String? markHint;
  final TextStyle style;
  final ValueListenable<Set<String>> current;
  final ValueListenable<String?> marked;
  final VoidCallback? onPlay;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final size = style.fontSize ?? 20;
    final text = Text.rich(
      TextSpan(
        children: [
          if (onPlay != null)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: LinePlayButton(
                  size: size * 0.95,
                  onPressed: onPlay!,
                  markHint: markHint,
                ),
              ),
            ),
          TextSpan(text: line.text),
        ],
      ),
      style: style,
    );
    final body = onTap == null
        ? text
        : MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(onTap: onTap, child: text),
          );
    final colors = ReaderColors.of(context);
    final clear = colors.followBar.withValues(alpha: 0);
    return ListenableSelector<(bool, bool)>(
      listenable: Listenable.merge([current, marked]),
      select: () => (current.value.contains(line.id), marked.value == line.id),
      child: body,
      builder: (context, state, child) {
        final (isCurrent, isMarked) = state;
        return Semantics(
          selected: isCurrent,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsetsDirectional.only(start: 9, end: 4),
            decoration: BoxDecoration(
              color: isMarked
                  ? colors.markedFill
                  : isCurrent
                  ? colors.followFill
                  : clear,
              border: BorderDirectional(
                start: BorderSide(
                  color: isCurrent ? colors.followBar : clear,
                  width: 3,
                ),
              ),
            ),
            child: child,
          ),
        );
      },
    );
  }
}

/// The small round play button before an aligned line (the site's
/// `.line-play`). Not part of a text selection. Marked (hollow, muted) when
/// [markHint] is set: the line plays another teacher than the reader's,
/// and the tooltip (long press, hover) says so.
class LinePlayButton extends StatelessWidget {
  const LinePlayButton({
    super.key,
    required this.size,
    required this.onPressed,
    this.markHint,
  });

  final double size;
  final VoidCallback onPressed;
  final String? markHint;

  @override
  Widget build(BuildContext context) {
    final other = markHint != null;
    final colors = ReaderColors.of(context);
    return SelectionContainer.disabled(
      child: Tooltip(
        message: markHint ?? 'Play the class from this line',
        child: Material(
          color: other ? Colors.transparent : colors.playFill,
          shape: CircleBorder(
            side: BorderSide(
              color: other ? colors.otherBorder : colors.playBorder,
              width: other ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: Icon(
                other ? Icons.play_arrow_outlined : Icons.play_arrow_rounded,
                size: size * 0.72,
                color: other ? colors.otherIcon : colors.playIcon,
                semanticLabel: other
                    ? 'Play from this line ($markHint)'
                    : 'Play from this line',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rebuilds [builder] only when [select]'s result changes as [listenable]
/// notifies (a `select` for plain listenables).
class ListenableSelector<T> extends StatefulWidget {
  const ListenableSelector({
    super.key,
    required this.listenable,
    required this.select,
    required this.builder,
    this.child,
  });

  final Listenable listenable;
  final T Function() select;
  final Widget Function(BuildContext context, T value, Widget? child) builder;
  final Widget? child;

  @override
  State<ListenableSelector<T>> createState() => _ListenableSelectorState<T>();
}

class _ListenableSelectorState<T> extends State<ListenableSelector<T>> {
  late T _value = widget.select();

  @override
  void initState() {
    super.initState();
    widget.listenable.addListener(_changed);
  }

  @override
  void didUpdateWidget(ListenableSelector<T> old) {
    super.didUpdateWidget(old);
    if (old.listenable != widget.listenable) {
      old.listenable.removeListener(_changed);
      widget.listenable.addListener(_changed);
    }
    _value = widget.select();
  }

  @override
  void dispose() {
    widget.listenable.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    final v = widget.select();
    if (v != _value) setState(() => _value = v);
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, widget.child);
}
