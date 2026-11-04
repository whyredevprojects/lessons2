import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

export '../text/chapter_layout.dart';

/// A chapter's alignment index prepared for the reader: which lines can
/// play, and each class's follow-along spans, computed once per class.
class ChapterFollowIndex {
  ChapterFollowIndex(this.data)
    : playableLines = {
        for (final l in data.lines)
          if (l.refs.isNotEmpty) l.lineId,
      };

  final ChapterAlignments data;

  /// Lines some class reads (they get a play affordance).
  final Set<String> playableLines;

  final _spans = <int, List<Span>>{};

  /// The follow-along spans of the class at [lecture] (an index into
  /// [ChapterAlignments.lectures]), computed on first use.
  List<Span> spansOf(int lecture) =>
      _spans[lecture] ??= data.lectureSpans(lecture);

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
  bool isQuiet(DateTime now) =>
      _last == null || now.difference(_last!) >= window;
}
