import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../data/study_settings.dart';

/// How the reader's body is split between the text and the guide.
enum SplitMode {
  /// The text above the guide (phones, portrait tablets).
  stacked,

  /// The guide on the left, the text on the physical right (wide screens,
  /// landscape phones).
  sideBySide,

  /// The guide alone (a body too small for two panes); the text stays
  /// mounted, out of sight, reached by the guide's "Show in text".
  guideOnly,
}

/// The split for a body of [size]: side by side from 900 px wide, or on a
/// landscape phone (under 480 px tall); the guide alone on a body under
/// 300 px tall and 600 px wide; else stacked.
SplitMode splitModeFor(Size size) {
  if (size.height < 300 && size.width < 600) return SplitMode.guideOnly;
  if (size.width >= 900) return SplitMode.sideBySide;
  if (size.width > size.height && size.height < 480) {
    return SplitMode.sideBySide;
  }
  return SplitMode.stacked;
}

/// The text and the guide in [mode], the text taking [ratio] of the body
/// (its height stacked, its width side by side), with a draggable divider
/// between them. Pure: the ratio is its owner's.
///
/// [text] is placed exactly once in every mode (it is the reader's own
/// scroll view and must stay mounted). Each pane is a labelled region, the
/// text first in traversal order wherever it sits.
///
/// With [onLinked], the divider carries a chain-link toggle beside its
/// grip, [linked] or not (the panes kept scrolled together); never in
/// [SplitMode.guideOnly], which has no divider.
class SplitLayout extends StatelessWidget {
  const SplitLayout({
    super.key,
    required this.mode,
    required this.ratio,
    required this.text,
    required this.guide,
    required this.onRatio,
    required this.onRatioEnd,
    required this.onReset,
    this.linked = false,
    this.onLinked,
  });

  final SplitMode mode;

  /// The text's share, within [minTextRatio]..[maxTextRatio].
  final double ratio;
  final Widget text;
  final Widget guide;

  /// A new share while the divider is dragged (or stepped by an assistive
  /// technology's increase and decrease).
  final ValueChanged<double> onRatio;

  /// The drag ended: the share last reported is the one to keep.
  final VoidCallback onRatioEnd;

  /// The divider double-tapped: back to the default share.
  final VoidCallback onReset;

  /// Whether the panes are kept scrolled together (the divider's toggle).
  final bool linked;

  /// The divider's link toggle flipped; null for no toggle.
  final ValueChanged<bool>? onLinked;

  /// The link toggle's name, tooltip and label.
  static const linkLabel = 'Keep text and guide together';

  static const dividerExtent = 24.0;

  @override
  Widget build(BuildContext context) {
    final textRegion = Semantics(
      container: true,
      label: 'Text',
      sortKey: const OrdinalSortKey(0),
      child: text,
    );
    final guideRegion = Semantics(
      container: true,
      label: 'Study guide',
      sortKey: const OrdinalSortKey(1),
      explicitChildNodes: true,
      child: guide,
    );
    if (mode == SplitMode.guideOnly) {
      return Stack(
        children: [
          Positioned.fill(child: Offstage(child: textRegion)),
          Positioned.fill(child: guideRegion),
        ],
      );
    }
    final axis = mode == SplitMode.stacked ? Axis.vertical : Axis.horizontal;
    return LayoutBuilder(
      builder: (context, box) {
        final total =
            (axis == Axis.vertical ? box.maxHeight : box.maxWidth) -
            dividerExtent;
        final textExtent = (total * ratio).clamp(0.0, total);
        final divider = SplitDivider(
          axis: axis,
          ratio: ratio,
          available: total,
          onRatio: onRatio,
          onRatioEnd: onRatioEnd,
          onReset: onReset,
          linked: linked,
          onLinked: onLinked,
        );
        if (axis == Axis.vertical) {
          return Column(
            children: [
              SizedBox(height: textExtent, child: textRegion),
              divider,
              Expanded(child: guideRegion),
            ],
          );
        }
        // The Hebrew stays on the physical right, whatever the locale.
        return Row(
          textDirection: TextDirection.ltr,
          children: [
            Expanded(child: guideRegion),
            divider,
            SizedBox(width: textExtent, child: textRegion),
          ],
        );
      },
    );
  }
}

/// The divider between the panes: a hairline with a grip on a 24 px hit
/// area, dragged along [axis] to change the text's share ([ratio] of
/// [available]), double-tapped to reset, and a slider to assistive
/// technologies ("Text 38%", in 5% steps). With [onLinked], a chain-link
/// toggle beside the grip ([linked] or not), apart from the divider's own
/// gestures.
class SplitDivider extends StatefulWidget {
  const SplitDivider({
    super.key,
    required this.axis,
    required this.ratio,
    required this.available,
    required this.onRatio,
    required this.onRatioEnd,
    required this.onReset,
    this.linked = false,
    this.onLinked,
  });

  /// The axis the panes are laid along (vertical: stacked).
  final Axis axis;
  final double ratio;
  final double available;
  final ValueChanged<double> onRatio;
  final VoidCallback onRatioEnd;
  final VoidCallback onReset;
  final bool linked;
  final ValueChanged<bool>? onLinked;

  static const step = 0.05;

  @override
  State<SplitDivider> createState() => _SplitDividerState();
}

class _SplitDividerState extends State<SplitDivider> {
  /// The share as dragged so far (the reported one may lag a frame).
  double? _dragged;

  /// Side by side the text is on the right: dragging right shrinks it.
  double get _sign => widget.axis == Axis.vertical ? 1 : -1;

  void _start(DragStartDetails _) => _dragged = widget.ratio;

  void _update(DragUpdateDetails d) {
    final delta = d.primaryDelta ?? 0;
    if (widget.available <= 0) return;
    final next = clampTextRatio(
      (_dragged ?? widget.ratio) + _sign * delta / widget.available,
    );
    _dragged = next;
    widget.onRatio(next);
  }

  void _end(DragEndDetails _) {
    _dragged = null;
    widget.onRatioEnd();
  }

  void _stepBy(double by) {
    widget.onRatio(clampTextRatio(widget.ratio + by));
    widget.onRatioEnd();
  }

  String _percent(double r) => 'Text ${(r * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final vertical = widget.axis == Axis.vertical;
    final up = clampTextRatio(widget.ratio + SplitDivider.step);
    final down = clampTextRatio(widget.ratio - SplitDivider.step);
    final grip = Container(
      width: vertical ? 32 : 4,
      height: vertical ? 4 : 32,
      decoration: BoxDecoration(
        color: scheme.outline,
        borderRadius: BorderRadius.circular(2),
      ),
    );
    final divider = Semantics(
      container: true,
      key: const ValueKey('study-divider'),
      slider: true,
      label: 'Text and study guide divider',
      value: _percent(widget.ratio),
      increasedValue: _percent(up),
      decreasedValue: _percent(down),
      onIncrease: up == widget.ratio ? null : () => _stepBy(SplitDivider.step),
      onDecrease: down == widget.ratio
          ? null
          : () => _stepBy(-SplitDivider.step),
      child: MouseRegion(
        cursor: vertical
            ? SystemMouseCursors.resizeRow
            : SystemMouseCursors.resizeColumn,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragStart: vertical ? _start : null,
          onVerticalDragUpdate: vertical ? _update : null,
          onVerticalDragEnd: vertical ? _end : null,
          onHorizontalDragStart: vertical ? null : _start,
          onHorizontalDragUpdate: vertical ? null : _update,
          onHorizontalDragEnd: vertical ? null : _end,
          onDoubleTap: widget.onReset,
          child: SizedBox(
            width: vertical ? double.infinity : SplitLayout.dividerExtent,
            height: vertical ? SplitLayout.dividerExtent : double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (vertical)
                  Divider(height: 1, color: scheme.outlineVariant)
                else
                  VerticalDivider(width: 1, color: scheme.outlineVariant),
                grip,
              ],
            ),
          ),
        ),
      ),
    );
    final onLinked = widget.onLinked;
    if (onLinked == null) return divider;
    // Beside the grip, over the divider (not inside its gesture detector,
    // whose double tap would hold a tap back).
    const gap = 20.0;
    final toggle = _LinkToggle(
      linked: widget.linked,
      onPressed: () => onLinked(!widget.linked),
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        divider,
        Transform.translate(
          offset: vertical
              ? const Offset(16 + gap, 0)
              : const Offset(0, 16 + gap),
          child: toggle,
        ),
      ],
    );
  }
}

/// The divider's chain link: whether the panes scroll together.
class _LinkToggle extends StatelessWidget {
  const _LinkToggle({required this.linked, required this.onPressed});

  final bool linked;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      key: const ValueKey('study-link'),
      container: true,
      button: true,
      toggled: linked,
      label: SplitLayout.linkLabel,
      onTap: onPressed,
      excludeSemantics: true,
      child: Tooltip(
        message: SplitLayout.linkLabel,
        excludeFromSemantics: true,
        child: InkResponse(
          onTap: onPressed,
          radius: 16,
          child: SizedBox.square(
            dimension: SplitLayout.dividerExtent,
            child: Icon(
              linked ? Icons.link : Icons.link_off,
              size: 18,
              color: linked ? scheme.primary : scheme.outline,
            ),
          ),
        ),
      ),
    );
  }
}
