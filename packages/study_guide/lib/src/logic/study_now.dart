import '../model/study_chapter.dart';
import '../model/study_index.dart';
import 'block_timeline.dart';

/// Where the class in the player is in the guide shown: on [block] (an index
/// into the guide's blocks; null past its last block here), and, past it,
/// the chapter it reads on into ([continuesIn]).
final class StudyNow {
  const StudyNow({this.block, this.continuesIn});

  final int? block;

  /// The next chapter's key, once the class is past its last block here and
  /// reads on into it.
  final String? continuesIn;

  @override
  bool operator ==(Object other) =>
      other is StudyNow &&
      other.block == block &&
      other.continuesIn == continuesIn;

  @override
  int get hashCode => Object.hash(block, continuesIn);

  @override
  String toString() => 'StudyNow($block, continuesIn: $continuesIn)';
}

/// The class [timeline] is of, at [seconds], in a guide whose index entry
/// is [entry]: its block ([BlockTimeline.currentAt]), or past the last one,
/// where it goes on to ([StudyLectureSpan.continuesIn]). Null when the class
/// has no block in the guide.
StudyNow? studyNowAt(
  BlockTimeline timeline,
  StudyChapterEntry entry,
  double seconds,
) {
  if (timeline.isEmpty) return null;
  final at = timeline.currentAt(seconds);
  if (at != null) return StudyNow(block: at.block);
  final span = entry.lectures.where((l) => l.id == timeline.lectureId);
  return StudyNow(continuesIn: span.firstOrNull?.continuesIn);
}

/// The phrases of [phrases] (by index) on any of [lines]: the followed
/// lines' translation, highlighted with them. A phrase the export mapped to
/// no line is never on one.
Set<int> phrasesOnLines(List<StudyPhrase> phrases, Set<String> lines) => {
  if (lines.isNotEmpty)
    for (final (i, p) in phrases.indexed)
      if (p.lines.any(lines.contains)) i,
};
