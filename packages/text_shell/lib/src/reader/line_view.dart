import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../text/chapter_lines.dart';
import 'reader_colors.dart';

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
    final body = onTap == null
        ? text
        : GestureDetector(onTap: onTap, child: text);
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
