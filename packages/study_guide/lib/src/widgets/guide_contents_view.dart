import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart';

import '../logic/guide_contents.dart';
import '../model/study_model.dart';
import 'block_view.dart';
import 'guide_parts.dart';
import 'prose.dart';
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
        label: context.l10n.contents,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InterfaceDirection(
              child: Padding(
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
                          context.l10n.contents,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ),
                    if (widget.onClose case final close?)
                      IconButton(
                        onPressed: close,
                        tooltip: context.l10n.close,
                        icon: const Icon(Icons.close),
                      )
                    else
                      const SizedBox(height: 40),
                  ],
                ),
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

/// The marked row's fill: the reader's, stronger on a light sheet, where
/// at its own strength it barely shows on the sheet's tinted surface.
Color _markFill(ReaderColors reader, ThemeData theme) {
  final fill = reader.followFill;
  return theme.brightness == Brightness.light
      ? fill.withValues(alpha: math.min(1, fill.a * 2))
      : fill;
}

/// The ink of [kind]'s label: its card's.
Color _inkOf(BuildContext context, StudyGuideBlockKind kind) {
  final colors = StudyColors.of(context);
  return switch (kind) {
    StudyGuideBlockKind.mashal => colors.sageInk,
    StudyGuideBlockKind.story => colors.slateInk,
    _ => Theme.of(context).colorScheme.onSurfaceVariant,
  };
}

/// The play button's label: "Play this mashal from 4:28", or in a guide of
/// more than one class the class its text names ([ordinal], its "Class 2 ·
/// 4:28"): "Play this section, class 2, from 22:26", so what is spoken
/// says what is shown.
String contentsPlayLabel(
  AppLocalizations words,
  BlockPlay play, {
  StudyGuideBlockKind? kind,
  int? ordinal,
}) {
  final what = kind == null
      ? words.section
      : kindLabel(words, kind).toLowerCase();
  final time = clockTime(play.start);
  return ordinal == null
      ? words.playThis(what, time)
      : words.playThisClass(what, ordinal, time);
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
        textDirection: guideTextDirection(section.title),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      );
    } else {
      label = '${kindLabel(context.l10n, entry.kind)}: ${entry.title}';
      title = Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: kindLabel(context.l10n, entry.kind).toUpperCase(),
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
    // The row's button fills the whole row, under its play button, so its
    // hover and focus shade the row edge to edge; the title above it lets
    // taps through. Its node keeps the ink well's tap and focus (Tab
    // reaches it); the visible title is left to its label.
    final button = Semantics(
      container: true,
      button: true,
      label: label,
      hint: entry == null ? context.l10n.showInGuide : null,
      selected: marked,
      identifier: id,
      child: InkWell(onTap: onTap, autofocus: autofocus),
    );
    final text = IgnorePointer(
      child: ExcludeSemantics(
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
    final start = contents.startOf(row);
    final pill = switch ((play, contents.pillText(context.l10n, start))) {
      (final play?, final text?) => Padding(
        padding: const EdgeInsetsDirectional.only(top: 8, end: 12),
        child: PlayPill(
          play: play,
          text: text,
          label: contentsPlayLabel(
            context.l10n,
            play,
            kind: entry?.kind,
            ordinal: contents.lectures.length > 1 && start != null
                ? contents.ordinalOf(start.lecture)
                : null,
          ),
        ),
      ),
      _ => null,
    };
    // Large text: the pill under the title rather than squeezing it.
    final stacked = MediaQuery.textScalerOf(context).scale(14) > 20;
    final content = pill == null
        ? text
        : stacked
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              text,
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
              Expanded(child: text),
              pill,
            ],
          );
    // The same widgets marked or not: the marker moving onto or off the
    // row mustn't remount it (its ink well's focus would be lost).
    // (A ColoredBox, not a Container: a Container without a colour leaves
    // its box out, which would change the tree.)
    return ColoredBox(
      color: marked ? _markFill(reader, theme) : Colors.transparent,
      child: CustomPaint(
        painter: marked
            ? RailPainter(
                progress: null,
                color: reader.followBar,
                textDirection: Directionality.of(context),
              )
            : null,
        child: Stack(
          children: [
            Positioned.fill(child: button),
            content,
          ],
        ),
      ),
    );
  }
}
