import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart';

import '../logic/guide_contents.dart';
import '../model/study_chapter.dart';
import 'block_view.dart';
import 'guide_parts.dart';
import 'study_colors.dart';

/// The guide's contents ([GuideContents]): its sections, each with its
/// titled meshalim, stories and digressions under it, and on each row a
/// play button that names where it starts in the classes. The row the
/// class is on ([current], a block) is marked, live. Pure: tapping a row
/// asks to show it in the guide ([onJump]); its play button is
/// [playOf]'s.
///
/// The rows are few (some fifty at most), so they are built at once: the
/// list opens with the marked row a third of the way down (else
/// [openAt]'s section, else at the top) and focus on it.
class GuideContentsView extends StatefulWidget {
  const GuideContentsView({
    super.key,
    required this.contents,
    required this.current,
    required this.onJump,
    required this.playOf,
    this.openAt,
    this.onClose,
  });

  final GuideContents contents;

  /// The block the class is on (null for none: no row is marked).
  final ValueListenable<int?> current;
  final ValueChanged<GuideContentsRow> onJump;

  /// A row's play button, or null when the guide doesn't know where it
  /// starts.
  final BlockPlay? Function(GuideContentsRow row) playOf;

  /// The section in view in the guide: where the list opens when no row
  /// is marked.
  final int? openAt;

  /// Shows a close button (the popover; a sheet has its drag handle).
  final VoidCallback? onClose;

  @override
  State<GuideContentsView> createState() => _GuideContentsViewState();
}

class _GuideContentsViewState extends State<GuideContentsView> {
  final _openRow = GlobalKey();
  late final GuideContentsRow? _opensAt;

  @override
  void initState() {
    super.initState();
    final marked = widget.contents.rowAt(widget.current.value);
    final at = widget.openAt;
    _opensAt =
        marked ??
        (at != null && at < widget.contents.sections.length
            ? (section: at, entry: null)
            : null);
    if (_opensAt != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final row = _openRow.currentContext;
        if (mounted && row != null) {
          Scrollable.ensureVisible(row, alignment: 1 / 3);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final contents = widget.contents;
    final first = contents.sections.isEmpty ? null : (section: 0, entry: null);
    final focusRow = _opensAt ?? first;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: 'Contents',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                16,
                widget.onClose == null ? 0 : 4,
                4,
                4,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Contents',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ),
                  if (widget.onClose case final close?)
                    IconButton(
                      onPressed: close,
                      tooltip: 'Close',
                      icon: const Icon(Icons.close),
                    )
                  else
                    const SizedBox(height: 40),
                ],
              ),
            ),
            Divider(height: 1, color: theme.colorScheme.outlineVariant),
            Flexible(
              child: SingleChildScrollView(
                // Not the route's: a popover's panel has its own.
                primary: false,
                padding: const EdgeInsets.only(top: 4, bottom: 12),
                child: ValueListenableBuilder<int?>(
                  valueListenable: widget.current,
                  builder: (context, block, _) {
                    final marked = contents.rowAt(block);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final s in contents.sections) ...[
                          for (final row in [
                            (section: s.section, entry: null),
                            for (var e = 0; e < s.entries.length; e++)
                              (section: s.section, entry: e),
                          ])
                            _ContentsRow(
                              key: row == _opensAt ? _openRow : null,
                              contents: contents,
                              row: row,
                              marked: row == marked,
                              childMarked:
                                  row.entry == null &&
                                  marked?.section == row.section &&
                                  marked?.entry != null,
                              autofocus: row == focusRow,
                              play: widget.playOf(row),
                              onTap: () => widget.onJump(row),
                            ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The ink of [kind]'s label: its card's.
Color _inkOf(BuildContext context, BlockKind kind) {
  final colors = StudyColors.of(context);
  return switch (kind) {
    BlockKind.mashal => colors.sageInk,
    BlockKind.story => colors.slateInk,
    _ => Theme.of(context).colorScheme.onSurfaceVariant,
  };
}

/// The play button's label: "Play this mashal from 4:28", "Play this
/// section, class 065, from 22:26".
String contentsPlayLabel(BlockPlay play, {BlockKind? kind}) {
  final what = kind == null ? 'section' : kindLabel(kind).toLowerCase();
  final time = clockTime(play.start);
  return switch (play.otherClass) {
    final other? => 'Play this $what, class $other, from $time',
    null => 'Play this $what from $time',
  };
}

class _ContentsRow extends StatelessWidget {
  const _ContentsRow({
    super.key,
    required this.contents,
    required this.row,
    required this.marked,
    required this.childMarked,
    required this.autofocus,
    required this.play,
    required this.onTap,
  });

  final GuideContents contents;
  final GuideContentsRow row;
  final bool marked;

  /// A section whose entry is marked: a dot beside its title.
  final bool childMarked;
  final bool autofocus;
  final BlockPlay? play;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reader = ReaderColors.of(context);
    final section = contents.sections[row.section];
    final entry = contents.entryOf(row);
    final Widget title;
    final String label;
    if (entry == null) {
      label = section.title;
      title = Text.rich(
        TextSpan(
          children: [
            TextSpan(text: section.title),
            if (childMarked)
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: ExcludeSemantics(
                  child: Container(
                    key: const ValueKey('study-contents-dot'),
                    width: 8,
                    height: 8,
                    margin: const EdgeInsetsDirectional.only(start: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: reader.followBar,
                    ),
                  ),
                ),
              ),
          ],
        ),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      );
    } else {
      label = '${kindLabel(entry.kind)}: ${entry.title}';
      title = Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: kindLabel(entry.kind).toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: _inkOf(context, entry.kind),
                letterSpacing: 0.8,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(text: ' · ', style: theme.textTheme.labelSmall),
            TextSpan(text: entry.title),
          ],
        ),
        style: theme.textTheme.bodyMedium,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    }
    final id = entry == null
        ? 'study-contents-section-${row.section}'
        : 'study-contents-block-${entry.firstBlock}';
    final tappable = Semantics(
      container: true,
      button: true,
      label: label,
      hint: entry == null ? 'Show in guide' : null,
      selected: marked,
      identifier: id,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        autofocus: autofocus,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: entry == null ? 48 : 44),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: entry == null ? 16 : 32,
              end: 8,
              top: 8,
              bottom: 8,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: title,
            ),
          ),
        ),
      ),
    );
    final pill = switch ((play, contents.pillText(contents.startOf(row)))) {
      (final play?, final text?) => Padding(
        padding: const EdgeInsetsDirectional.only(top: 8, end: 12),
        child: PlayPill(
          play: play,
          text: text,
          label: contentsPlayLabel(play, kind: entry?.kind),
        ),
      ),
      _ => null,
    };
    // Large text: the pill under the title rather than squeezing it.
    final stacked = MediaQuery.textScalerOf(context).scale(14) > 20;
    final body = pill == null
        ? tappable
        : stacked
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              tappable,
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: pill,
                ),
              ),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: tappable),
              pill,
            ],
          );
    if (!marked) return body;
    return Container(
      color: reader.followFill.withValues(alpha: reader.followFill.a * 0.6),
      child: CustomPaint(
        painter: RailPainter(
          progress: null,
          color: reader.followBar,
          textDirection: Directionality.of(context),
        ),
        child: body,
      ),
    );
  }
}
