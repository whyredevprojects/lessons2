import 'package:flutter/foundation.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ui/ui.dart' show clockTime;

import '../data/line_words.dart';
import '../text/chapter_lines.dart';
import 'reader_providers.dart' show ClassStart;
import 'reader_colors.dart';
import 'words_highlight.dart';

export 'reader_colors.dart' show readerAccent;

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
    this.words,
    this.markHint,
    this.onPlay,
    this.onTap,
    this.classStart,
  });

  final ReaderLine line;

  /// Set on a class's first line on the chapter when the class talks a
  /// while before it: a row above the words plays the class from its start.
  final LineClassStart? classStart;

  /// Set when this line plays other than what the reader chose: the play
  /// button is marked and its tooltip says this.
  final String? markHint;
  final TextStyle style;
  final ValueListenable<Set<String>> current;
  final ValueListenable<String?> marked;

  /// The words being read, highlighted when they are this line's; null when
  /// the book's data doesn't have them.
  final ValueListenable<LineWords?>? words;
  final VoidCallback? onPlay;

  /// A tap on the line's words (not its play button). It doesn't play, so
  /// the line keeps the text cursor of selectable text.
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
    final colors = ReaderColors.of(context);
    final read = this.words;
    final marks = read == null
        ? text
        : WordsHighlight(
            lineId: line.id,
            words: read,
            leading: onPlay == null ? 0 : 1,
            color: colors.wordsFill,
            child: text,
          );
    final words = onTap == null
        ? marks
        : GestureDetector(onTap: onTap, child: marks);
    final start = classStart;
    final body = start == null
        ? words
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClassStartRow(start: start, size: size),
              words,
            ],
          );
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

/// What [ReaderLineView] shows above a class's first line on a chapter
/// when the class starts well before it: [label] says how much earlier,
/// [onPlay] plays the class from there.
@immutable
class LineClassStart {
  const LineClassStart({required this.label, required this.onPlay});

  final String label;
  final VoidCallback onPlay;
}

/// What a class's start row says ([classStartsOn], [classStartAt]): the
/// class's start, or its part's on a tape that reads two chapters (as the
/// player's intro offer says), and how much earlier than [before] (what the
/// row stands above; null for a line) that is.
String classStartLabel(
  AppLocalizations words,
  ClassStart start, {
  String? before,
}) => words.startLabel(
  start.isClassStart ? words.startOfClass : words.startOfChapterInClass,
  clockTime(start.earlier),
  before ?? words.thisLine,
);

/// The compact "Start of class" row above a class's first line (or, in a
/// plugin's pane, above the first of the class it shows): a small play icon
/// and its label, in the play button's colours. Not part of a text
/// selection.
class ClassStartRow extends StatelessWidget {
  const ClassStartRow({super.key, required this.start, required this.size});

  final LineClassStart start;

  /// The font size of what it stands above; the row is drawn smaller.
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = ReaderColors.of(context);
    final theme = Theme.of(context);
    final style = (theme.textTheme.labelMedium ?? const TextStyle()).copyWith(
      color: colors.playIcon,
      fontSize: (size * 0.62).clamp(11.0, 16.0),
    );
    final iconSize = (style.fontSize ?? 12) * 1.3;
    return SelectionContainer.disabled(
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Semantics(
          container: true,
          button: true,
          label: start.label,
          excludeSemantics: true,
          onTap: start.onPlay,
          child: InkWell(
            key: const ValueKey('reader-class-start'),
            onTap: start.onPlay,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.play_circle_outline_rounded,
                    size: iconSize,
                    color: colors.playIcon,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: InterfaceDirection(
                      child: Text(start.label, style: style),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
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
        message: markHint ?? context.l10n.playClassFromLine,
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
                    ? context.l10n.playFromLineHint(markHint!)
                    : context.l10n.playFromLine,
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
