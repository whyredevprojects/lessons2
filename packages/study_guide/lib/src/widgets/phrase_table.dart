import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell_plugin.dart';

import '../logic/study_now.dart';
import '../model/study_chapter.dart';
import 'block_view.dart';
import 'prose.dart';

/// The book's words in the guide (phrases, incipits): its serif at 0.85 of
/// the reader's size.
TextStyle guideHebrewStyle(BuildContext context, double fontScale) {
  final theme = Theme.of(context);
  return hebrewStyle(
    (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(
      fontSize: 0.85 * ReaderTextScope.baseFontSize * fontScale,
      height: 1.5,
      color: theme.colorScheme.onSurfaceVariant,
    ),
  );
}

/// A passage's translation, phrase by phrase, under a "Translation"
/// disclosure: each phrase's Hebrew (small, muted, right-to-left) with its
/// English, side by side in two columns when there is room (a phrase the
/// class reads without translating is its Hebrew alone). A phrase of a
/// line being followed ([current]) is highlighted with it; tapping one
/// shows its line in the text ([onReveal]).
class PhraseTable extends StatelessWidget {
  const PhraseTable({
    super.key,
    required this.phrases,
    required this.current,
    required this.fontScale,
    required this.expanded,
    required this.onToggle,
    this.twoColumns = false,
    this.knownLines = const {},
    this.onReveal,
    this.wrapRow,
  });

  final List<StudyPhrase> phrases;
  final ValueListenable<Set<String>> current;
  final double fontScale;
  final bool expanded;

  /// Wraps each row (by phrase index): for a list that tracks where its
  /// rows are.
  final Widget Function(int index, Widget row)? wrapRow;
  final VoidCallback onToggle;

  /// English and Hebrew side by side (a wide pane: [twoColumnsFrom]).
  final bool twoColumns;

  /// The chapter's line ids; a phrase reveals its first line among them.
  final Set<String> knownLines;
  final ValueChanged<String>? onReveal;

  Widget _wrap(int i, Widget row) => wrapRow?.call(i, row) ?? row;

  /// From this pane width the phrases are a two-column table.
  static const twoColumnsFrom = 560.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      // The end inset of the blocks' prose and cards, so a highlighted
      // row stops where they do.
      padding: const EdgeInsetsDirectional.only(
        start: BlockView.marginWidth,
        end: 8,
        top: 4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SelectionContainer.disabled(
              child: MergeSemantics(
                child: Semantics(
                  expanded: expanded,
                  child: TextButton.icon(
                    onPressed: onToggle,
                    icon: Icon(
                      expanded ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                    ),
                    label: const Text('Translation'),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.onSurfaceVariant,
                      minimumSize: const Size(40, 40),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (expanded)
            for (final (i, p) in phrases.indexed)
              _wrap(
                i,
                _PhraseRow(
                  key: ValueKey('study-phrase-$i'),
                  phrase: p,
                  wide: twoColumns,
                  current: current,
                  fontScale: fontScale,
                  reveal: switch (p.lines
                      .where(knownLines.contains)
                      .firstOrNull) {
                    final line? when onReveal != null => () => onReveal!(line),
                    _ => null,
                  },
                ),
              ),
        ],
      ),
    );
  }
}

/// The translation of the line being read, above the block the class is
/// on: the phrases of [phrases] on the followed lines ([current]),
/// highlighted. Follow keeps the block in view, and a passage's phrases
/// come before its blocks, so without it the highlighted phrases would sit
/// above the view. Nothing while no phrase is on a followed line.
///
/// While [frozen] (the guide's follow paused) it keeps the rows it shows,
/// so the list doesn't change height under the reader; their highlight
/// still follows.
class NowReadingPhrases extends StatefulWidget {
  const NowReadingPhrases({
    super.key,
    required this.phrases,
    required this.current,
    required this.fontScale,
    this.frozen = false,
    this.twoColumns = false,
    this.knownLines = const {},
    this.onReveal,
  });

  final List<StudyPhrase> phrases;
  final ValueListenable<Set<String>> current;
  final double fontScale;
  final bool frozen;
  final bool twoColumns;
  final Set<String> knownLines;
  final ValueChanged<String>? onReveal;

  @override
  State<NowReadingPhrases> createState() => _NowReadingPhrasesState();
}

class _NowReadingPhrasesState extends State<NowReadingPhrases> {
  /// The rows shown, as a key ("1,2"; empty for none).
  String _rows = '';

  String _select() {
    if (!widget.frozen) {
      final on = phrasesOnLines(widget.phrases, widget.current.value).toList()
        ..sort();
      _rows = on.join(',');
    }
    return _rows;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final phrases = widget.phrases;
    return ListenableSelector<String>(
      listenable: widget.current,
      select: _select,
      builder: (context, key, _) {
        if (key.isEmpty) return const SizedBox.shrink();
        final on = [for (final i in key.split(',')) int.parse(i)];
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Column(
            key: const ValueKey('study-now-reading'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, top: 2),
                child: Text(
                  'Now reading',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              for (final i in on)
                if (i < phrases.length)
                  _PhraseRow(
                    phrase: phrases[i],
                    wide: widget.twoColumns,
                    current: widget.current,
                    fontScale: widget.fontScale,
                    reveal: switch (phrases[i].lines
                        .where(widget.knownLines.contains)
                        .firstOrNull) {
                      final line? when widget.onReveal != null =>
                        () => widget.onReveal!(line),
                      _ => null,
                    },
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _PhraseRow extends StatelessWidget {
  const _PhraseRow({
    super.key,
    required this.phrase,
    required this.wide,
    required this.current,
    required this.fontScale,
    this.reveal,
  });

  final StudyPhrase phrase;
  final bool wide;
  final ValueListenable<Set<String>> current;
  final double fontScale;
  final VoidCallback? reveal;

  @override
  Widget build(BuildContext context) {
    final reader = ReaderColors.of(context);
    final hebrew = Directionality(
      textDirection: TextDirection.rtl,
      child: Text(
        phrase.he,
        // Flush right (the start, right to left) in either layout.
        textAlign: TextAlign.start,
        style: guideHebrewStyle(context, fontScale),
      ),
    );
    final english = switch (phrase.en) {
      final en? => Text.rich(
        TextSpan(
          children: inlineSpans(en.paragraphs.expand((p) => p).toList()),
        ),
        style: guideProseStyle(context, fontScale),
      ),
      null => null,
    };
    final row = wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // An untranslated phrase keeps its Hebrew in the right column.
              Expanded(child: english ?? const SizedBox.shrink()),
              const SizedBox(width: 16),
              Expanded(child: hebrew),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [hebrew, ?english],
          );
    return ListenableSelector<bool>(
      listenable: current,
      select: () => phrasesOnLines([phrase], current.value).isNotEmpty,
      child: row,
      builder: (context, isCurrent, child) => Semantics(
        container: true,
        selected: isCurrent,
        button: reveal != null,
        onTapHint: reveal == null ? null : 'show in the text',
        child: MouseRegion(
          cursor: reveal == null ? MouseCursor.defer : SystemMouseCursors.click,
          child: GestureDetector(
            onTap: reveal,
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(vertical: 2),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isCurrent
                    ? reader.followFill
                    : reader.followFill.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(6),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
