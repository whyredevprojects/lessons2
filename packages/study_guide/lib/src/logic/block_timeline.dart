import '../model/study_chapter.dart';

/// Where one class is in a guide at a moment: on block [block] (an index
/// into [StudyChapter.blocks]), [progress] of the way through it (0 to 1).
final class BlockAt {
  const BlockAt(this.block, this.progress);

  final int block;
  final double progress;

  @override
  bool operator ==(Object other) =>
      other is BlockAt && other.block == block && other.progress == progress;

  @override
  int get hashCode => Object.hash(block, progress);

  @override
  String toString() => 'BlockAt($block, $progress)';
}

/// One stretch of the class in the timeline: block [block] from [start] to
/// [end] seconds.
typedef TimelineEntry = ({int block, double start, double end});

/// Which block of a guide one class is on, at any moment of it: built from
/// every block's audio entries for that class (a block can have more than
/// one: a point said twice), sorted by start.
///
/// The rules mirror the reader's follow-along (`followSpans`): before the
/// class's first block here (its intro) that block is current, from its
/// start; between blocks (a pause, a stretch no block was written from) the
/// last block started stays current, fully played; after the class's last
/// block here none is ([isPast]). Where two entries cover the same moment
/// (a recap, a block placed out of its time order), the first in document
/// order wins. Entries without a start are left out (never current).
final class BlockTimeline {
  BlockTimeline._(this.lectureId, this.entries)
    : _maxEnd = _prefixMaxEnd(entries);

  factory BlockTimeline(StudyChapter guide, String lectureId) {
    final entries = <TimelineEntry>[];
    for (final (i, block) in guide.blocks.indexed) {
      for (final a in block.audio) {
        final start = a.start;
        if (a.lecture != lectureId || start == null) continue;
        final end = a.end;
        entries.add((
          block: i,
          start: start,
          end: end == null || end < start ? start : end,
        ));
      }
    }
    // Equal starts keep document order.
    entries.sort((a, b) {
      final byStart = a.start.compareTo(b.start);
      return byStart != 0 ? byStart : a.block.compareTo(b.block);
    });
    return BlockTimeline._(lectureId, List.unmodifiable(entries));
  }

  final String lectureId;

  /// By start, then document order.
  final List<TimelineEntry> entries;

  /// The furthest end among entries[0..i], so a search for the entries
  /// covering a moment stops as soon as none before can.
  final List<double> _maxEnd;

  static List<double> _prefixMaxEnd(List<TimelineEntry> entries) {
    final out = <double>[];
    var max = double.negativeInfinity;
    for (final e in entries) {
      if (e.end > max) max = e.end;
      out.add(max);
    }
    return out;
  }

  bool get isEmpty => entries.isEmpty;

  /// When the class's last block here ends (null without any).
  double? get end => _maxEnd.lastOrNull;

  /// Whether [seconds] is past the class's last block here.
  bool isPast(double seconds) => end != null && seconds >= end!;

  /// The block the class is on at [seconds] (the rules above), or null
  /// when it has no block here or is past its last one.
  BlockAt? currentAt(double seconds) {
    if (entries.isEmpty || isPast(seconds)) return null;
    // The last entry starting at or before the moment.
    var lo = 0, hi = entries.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (entries[mid].start <= seconds) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    final last = lo - 1;
    // The intro: the first block, from its start.
    if (last < 0) return BlockAt(entries.first.block, 0);
    // The entries covering the moment; the first in document order wins.
    TimelineEntry? covering;
    for (var i = last; i >= 0 && _maxEnd[i] > seconds; i--) {
      final e = entries[i];
      if (e.end > seconds && (covering == null || e.block < covering.block)) {
        covering = e;
      }
    }
    if (covering != null) {
      final length = covering.end - covering.start;
      return BlockAt(
        covering.block,
        length <= 0 ? 1 : ((seconds - covering.start) / length).clamp(0.0, 1.0),
      );
    }
    // Between blocks: the last one started, done.
    return BlockAt(entries[last].block, 1);
  }
}
