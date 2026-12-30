import '../model/study_model.dart';

/// Which study guide the reader shows on a chapter, or why none.
sealed class GuideChoice {
  const GuideChoice();
}

/// The guide of [guide]'s series on the chapter. [playing] is the class in
/// the player when the guide was written from it (the now-playing focus),
/// else null: the reader's teacher's guide, with nothing marked as playing.
final class GuideShown extends GuideChoice {
  const GuideShown(this.guide, {this.playing});

  final StudyGuideRef guide;
  final String? playing;

  @override
  bool operator ==(Object other) =>
      other is GuideShown && other.guide == guide && other.playing == playing;

  @override
  int get hashCode => Object.hash(guide, playing);

  @override
  String toString() => 'GuideShown($guide, playing: $playing)';
}

/// No guide is shown; [reason] says why.
final class NoGuide extends GuideChoice {
  const NoGuide(this.reason, {this.guided = const []});

  final NoGuideReason reason;

  /// The series that have guides, with the chapters they cover (for "Only
  /// for classes that have a study guide (…: chapters 1–5, 9, 10)"); empty
  /// until the index is known.
  final List<StudyIndexSeries> guided;

  @override
  bool operator ==(Object other) =>
      other is NoGuide && other.reason == reason && other._ids == _ids;

  String get _ids => guided.map((s) => s.id).join('\n');

  @override
  int get hashCode => Object.hash(reason, _ids);

  @override
  String toString() => 'NoGuide($reason)';
}

enum NoGuideReason {
  /// The index is still being read.
  loading,

  /// The index could not be read and none is cached: it needs a connection
  /// the first time.
  unreachable,

  /// The class in the player reads this chapter and has no guide of it (the
  /// reader shows the plain text, not its teacher's guide).
  playingHasNone,

  /// Neither the class in the player nor the reader's teacher has a guide
  /// of this chapter.
  none,
}

/// The guide for chapter [chapterKey] (the design's D2 and D3).
///
/// [index] is the study index: null while it is read ([loading]), or
/// [unreachable]. [loadedLecture] is the class in the player, playing or
/// not; [loadedReadsChapter] whether it reads this chapter (the reader's
/// chosen class). [seriesIds] are the reader's shiur and, after it, its
/// teacher's others (catalog series ids).
///
/// The guide is that of the loaded class's series when the index lists the
/// class on this chapter, with it as the focus. Else, when the loaded class
/// reads this chapter, none (its teacher has no guide here). Else the
/// guide of the first of [seriesIds] that has one, nothing playing in it. With [anyTeacher], a chapter the teacher has no guide of
/// shows the index's first, whoever's it is; never while the loaded class
/// reads this chapter.
GuideChoice chooseGuide({
  required StudyIndex? index,
  bool loading = false,
  required String chapterKey,
  String? loadedLecture,
  bool loadedReadsChapter = false,
  List<String> seriesIds = const [],
  bool anyTeacher = false,
}) {
  if (index == null) {
    return NoGuide(loading ? NoGuideReason.loading : NoGuideReason.unreachable);
  }
  final guides = index.guidesOf(chapterKey);
  final guided = [
    for (final s in index.series)
      if (s.chapters.isNotEmpty) s,
  ];
  if (loadedLecture != null) {
    for (final g in guides) {
      if (g.entry.lectureIndex(loadedLecture) != null) {
        return GuideShown(g, playing: loadedLecture);
      }
    }
    if (loadedReadsChapter) {
      return NoGuide(NoGuideReason.playingHasNone, guided: guided);
    }
  }
  for (final id in seriesIds) {
    for (final g in guides) {
      if (g.series.catalogSeriesId == id) return GuideShown(g);
    }
  }
  if (anyTeacher && guides.isNotEmpty) return GuideShown(guides.first);
  return NoGuide(NoGuideReason.none, guided: guided);
}

/// Chapter numbers as a short list of ranges: `[1, 2, 3, 4, 5, 9, 10]` as
/// "1–5, 9, 10" (runs of three or more joined).
String chapterRanges(Iterable<int> numbers) {
  final sorted = numbers.toSet().toList()..sort();
  final parts = <String>[];
  var i = 0;
  while (i < sorted.length) {
    var j = i;
    while (j + 1 < sorted.length && sorted[j + 1] == sorted[j] + 1) {
      j++;
    }
    if (j - i >= 2) {
      parts.add('${sorted[i]}–${sorted[j]}');
    } else {
      for (var k = i; k <= j; k++) {
        parts.add('${sorted[k]}');
      }
    }
    i = j + 1;
  }
  return parts.join(', ');
}

/// The chapter number of a key such as `chapter_09`, or null.
int? chapterNumber(String key) {
  final m = RegExp(r'^chapter_(\d+)$').firstMatch(key);
  return m == null ? null : int.parse(m.group(1)!);
}
