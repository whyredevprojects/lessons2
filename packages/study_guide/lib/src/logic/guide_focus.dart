import 'block_timeline.dart';
import 'class_starts.dart';

/// What a play from the guide was made from: the item the guide holds on
/// while the class is in it ([GuideFocus]).
sealed class FocusTarget {
  const FocusTarget();
}

/// A block's play button, its "Start of class" row, or a contents row of a
/// titled mashal, story or digression.
final class BlockFocus extends FocusTarget {
  const BlockFocus(this.block);

  final int block;

  @override
  bool operator ==(Object other) => other is BlockFocus && other.block == block;

  @override
  int get hashCode => block.hashCode;
}

/// A phrase's play button: phrase [phrase] of passage [passage] of section
/// [section].
final class PhraseFocus extends FocusTarget {
  const PhraseFocus(this.section, this.passage, this.phrase);

  final int section, passage, phrase;

  @override
  bool operator ==(Object other) =>
      other is PhraseFocus &&
      other.section == section &&
      other.passage == passage &&
      other.phrase == phrase;

  @override
  int get hashCode => Object.hash(section, passage, phrase);
}

/// A section title's play button, or a contents row of a section.
final class SectionFocus extends FocusTarget {
  const SectionFocus(this.section);

  final int section;

  @override
  bool operator ==(Object other) =>
      other is SectionFocus && other.section == section;

  @override
  int get hashCode => section.hashCode;
}

/// One of the overview's "Hear him sum it up" buttons.
final class OverviewFocus extends FocusTarget {
  const OverviewFocus();

  @override
  bool operator ==(Object other) => other is OverviewFocus;

  @override
  int get hashCode => 0;
}

/// What the guide holds on after a play from it: [target], while class
/// [lecture] is from [from] to [to] seconds. The guide's following leaves
/// the list where it is meanwhile, so what the listener played stays where
/// they played it; once the class leaves that stretch, following goes on.
///
/// Until the player reports a position inside it ([landed]), positions
/// outside it are the player's old ones (a seek on its way, a class
/// loading) and don't end it.
final class GuideFocus {
  const GuideFocus({
    required this.target,
    required this.lecture,
    required this.from,
    required this.to,
    this.landed = false,
  });

  /// How far before [from] a seek may land (seeks land a little early).
  static const slack = 0.5;

  final FocusTarget target;
  final String lecture;
  final double from, to;
  final bool landed;

  /// The focus once the player reports class [lecture] at [seconds] (null
  /// [seconds]: not known yet, a class loading or a seek on its way): this,
  /// landed, or null when the class has left the stretch.
  GuideFocus? at(String? lecture, double? seconds) {
    if (seconds == null) return this;
    final inside =
        lecture == this.lecture && seconds >= from - slack && seconds < to;
    if (inside) {
      return landed
          ? this
          : GuideFocus(
              target: target,
              lecture: this.lecture,
              from: from,
              to: to,
              landed: true,
            );
    }
    return landed ? null : this;
  }

  @override
  String toString() =>
      'GuideFocus($target, $lecture, $from–$to${landed ? ', landed' : ''})';
}

/// A stretch with no end known, or none after it: how long the focus holds.
const _noEnd = 30.0;

/// The focus of a play of [target] made from class [lecture] at [start]
/// seconds, its audio ending at [end]; [timeline] is that class's in the
/// guide (null or empty: the item's own stretch).
///
/// It holds from [start] (from the class's start when the play is the
/// first of the class here, [isFirstInGuide]: the shell may play its intro,
/// which holds that block) until the next block the class says starts after
/// what was played (the timeline's hold, so the guide moves on when its
/// current block does):
/// - a block: its own stretch (even where an earlier block's overlaps it);
/// - a phrase or a section's title: the block the class is on there, and
///   the phrase's own audio if longer;
/// - the overview: its own audio.
GuideFocus focusOf(
  FocusTarget target, {
  required String lecture,
  required double start,
  double? end,
  BlockTimeline? timeline,
}) {
  final entries = timeline?.entries ?? const <TimelineEntry>[];
  final own = end != null && end > start ? end : null;
  if (timeline == null || entries.isEmpty) {
    return GuideFocus(
      target: target,
      lecture: lecture,
      from: start,
      to: own ?? start + _noEnd,
    );
  }
  final from = isFirstInGuide(timeline, start) ? 0.0 : start;
  final double stretchEnd;
  switch (target) {
    case OverviewFocus():
      return GuideFocus(
        target: target,
        lecture: lecture,
        from: start,
        to: own ?? _holdUntil(entries, start, start + _noEnd),
      );
    case BlockFocus(:final block):
      stretchEnd = own ?? _blockStretch(entries, block, start)?.end ?? start;
    case PhraseFocus() || SectionFocus():
      final b = _blockEndAt(timeline, start);
      stretchEnd = own == null || b > own ? b : own;
  }
  var to = _holdUntil(entries, stretchEnd, stretchEnd);
  if (to <= from) to = from + _noEnd;
  return GuideFocus(target: target, lecture: lecture, from: from, to: to);
}

/// Block [block]'s stretch of the class at or after [start] (the first,
/// for a play from before it: its "Start of class" row).
TimelineEntry? _blockStretch(
  List<TimelineEntry> entries,
  int block,
  double start,
) {
  for (final e in entries) {
    if (e.block == block && e.end > start - GuideFocus.slack) return e;
  }
  return null;
}

/// Where the block the class is on at [seconds] ends: its stretch covering
/// that moment, the first block's for its intro, else [seconds] (a gap).
double _blockEndAt(BlockTimeline timeline, double seconds) {
  final entries = timeline.entries;
  final at = timeline.currentAt(seconds)?.block;
  if (at == null) return seconds;
  if (seconds < entries.first.start) return entries.first.end;
  for (final e in entries) {
    if (e.block == at && e.start <= seconds && e.end > seconds) return e.end;
  }
  return seconds;
}

/// The start of the first stretch starting at or after [seconds] (where the
/// timeline's current block next changes), or [none] without one.
double _holdUntil(List<TimelineEntry> entries, double seconds, double none) {
  double? next;
  for (final e in entries) {
    if (e.start >= seconds && (next == null || e.start < next)) next = e.start;
  }
  return next ?? none;
}
