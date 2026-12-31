import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import '../data/line_words.dart';

export '../text/chapter_lines.dart';

/// A chapter's alignment index prepared for the reader: which lines can
/// play, and each class's follow-along spans, computed once per class.
class ChapterFollowIndex {
  ChapterFollowIndex(this.data)
    : playableLines = {
        for (final l in data.lines)
          if (l.refs.isNotEmpty) l.lineId,
      },
      followed = {
        for (final l in data.lines)
          for (final r in l.refs) data.lectures[r.lecture].id,
      };

  final ChapterAlignments data;

  /// The classes (ids) known to read some line here. The others are on the
  /// chapter, but nothing says when they read what: they play, and the text
  /// can't follow them.
  final Set<String> followed;

  /// Lines some class reads (they get a play affordance).
  final Set<String> playableLines;

  final _spans = <int, List<Span>>{};

  /// The follow-along spans of the class at [lecture] (an index into
  /// [ChapterAlignments.lectures]), computed on first use: [followSpans].
  List<Span> spansOf(int lecture) =>
      _spans[lecture] ??= followSpans(data, lecture);

  /// The spans of [lectureId], or null when that class does not read this
  /// chapter.
  List<Span>? spansFor(String? lectureId) {
    if (lectureId == null) return null;
    final i = data.lectureIndex(lectureId);
    return i == null ? null : spansOf(i);
  }

  /// This chapter's entry for [lectureId], or null when it does not read
  /// this chapter.
  ChapterAlignmentsLecture? lecture(String? lectureId) {
    if (lectureId == null) return null;
    final i = data.lectureIndex(lectureId);
    return i == null ? null : data.lectures[i];
  }

  /// The span (current line ids) of [lectureId] at [position], or null when
  /// that class does not read this chapter or no line is current then.
  Span? currentSpan(String? lectureId, Duration position) {
    final spans = spansFor(lectureId);
    return spans == null ? null : spanAt(spans, secondsOf(position));
  }
}

/// The reader's follow-along spans of class [lecture] on [data]'s chapter:
/// the package's spans (`lectureSpans`), except that
///
/// - before its first line here, from the start of the class's part on the
///   chapter (`chapterStartSeconds`, else the class's start), that first
///   line is current: the intro leads up to it, and it is where the class
///   is in the text (where the reader is taken to it, too: [classLineAt]);
/// - a line stays current until the class reads its next line here, however
///   long the teacher explains in between: while the class is between two
///   of its lines, the last one read is where it is in the text.
///
/// Only after its last line here does the package's hold ([holdSeconds])
/// end the follow-along, as the class moves on to another chapter or ends.
///
/// The site drops the line [holdSeconds] after its end even between lines,
/// and shows none before the first; the app deliberately keeps the
/// reader's place.
List<Span> followSpans(ChapterAlignments data, int lecture) {
  final held = data.lectureSpans(lecture);
  if (held.isEmpty) return held;
  final joined = data.lectureSpans(lecture, hold: double.infinity);
  // Same items, same groups: only the ends differ.
  final spans = [...joined.take(joined.length - 1), held.last];
  final first = spans.first;
  final part = data.lectures[lecture].chapterStartSeconds ?? 0;
  if (part >= first.start) return spans;
  return [Span(part, first.end, first.keys), ...spans.skip(1)];
}

/// The lines the class may be on during [span] (one of [spans], its
/// [followSpans]), in [order] (the chapter's line ids in reading order):
/// from the line last read through the next one it reads. In between it is
/// known only to be past the one and not yet at the other (the teacher
/// explains, or reads lines the alignment missed), so a reader anywhere
/// there is with the class.
///
/// A line read again is the same place, not the next. After the class's last
/// line here nothing bounds it, so the rest of the chapter counts. When the
/// class goes back to an earlier line next, only the current one does.
List<String> followRange(List<String> order, List<Span> spans, Span span) {
  final at = [
    for (final (i, id) in order.indexed)
      if (span.keys.contains(id)) i,
  ];
  if (at.isEmpty) return const [];
  final next = spans
      .skipWhile((s) => s.start <= span.start)
      .where((s) => !s.keys.every(span.keys.contains))
      .firstOrNull;
  final end = next == null
      ? order.length - 1
      : order.indexWhere(next.keys.contains);
  return order.sublist(at.first, (end > at.last ? end : at.last) + 1);
}

/// The last of [words] (in time order) started by [t], or null before the
/// first.
LineWords? wordsAt(List<LineWords> words, double t) {
  var lo = 0;
  var hi = words.length;
  while (lo < hi) {
    final mid = (lo + hi) >> 1;
    if (words[mid].start <= t) {
      lo = mid + 1;
    } else {
      hi = mid;
    }
  }
  return lo == 0 ? null : words[lo - 1];
}

/// [d] in (fractional) seconds, the unit of the alignment data.
double secondsOf(Duration d) =>
    d.inMicroseconds / Duration.microsecondsPerSecond;

/// [seconds] (the alignment data's unit) as a [Duration]; the inverse of
/// [secondsOf], to the microsecond.
Duration durationOfSeconds(double seconds) =>
    Duration(microseconds: (seconds * Duration.microsecondsPerSecond).round());

/// Remembers when the reader last scrolled by hand, so follow along does not
/// pull the text away while they are looking elsewhere (the site's 5 s rule).
class ScrollQuiet {
  ScrollQuiet({this.window = const Duration(seconds: 5)});

  final Duration window;
  DateTime? _last;

  void userScrolled(DateTime now) => _last = now;

  /// True when the reader has not scrolled within [window] before [now].
  bool isQuiet(DateTime now) => left(now) == Duration.zero;

  /// How long after [now] the window ends (zero when it has).
  Duration left(DateTime now) {
    final last = _last;
    if (last == null) return Duration.zero;
    final rest = window - now.difference(last);
    return rest > Duration.zero ? rest : Duration.zero;
  }
}
