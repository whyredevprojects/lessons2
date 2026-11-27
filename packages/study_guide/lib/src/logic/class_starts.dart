import 'package:shaar_hayichud_data/shaar_hayichud_data.dart'
    show ChapterAlignments;
import 'package:text_shell/text_shell_plugin.dart';

import '../model/study_model.dart';
import 'block_timeline.dart';

/// Whether a play of the class of [timeline] from [seconds] starts it at
/// the first of it the guide shows: at or before its first block here
/// (the block its intro holds), so the shell's rule for a class's first
/// line applies (`ReaderScope.playAt`'s `first`). False for a class with
/// no block here.
bool isFirstInGuide(BlockTimeline timeline, double seconds) {
  final first = timeline.entries.firstOrNull;
  return first != null && seconds <= first.start;
}

/// The classes of [guide] that talk well before their first block here
/// (an intro the guide was not written from), by that block's index, with
/// where each starts on [data]'s chapter: the text's rule (`classStartAt`),
/// for the "Start of class" row above the block, as above a class's first
/// line in the text. [timelineOf] gives a class's timeline. Classes in the
/// order the guide first cites them, [playing] first, so it keeps a block
/// two classes start on.
Map<int, ClassStart> guideClassStarts(
  StudyGuide guide,
  ChapterAlignments data,
  BlockTimeline Function(String lectureId) timelineOf, {
  String? playing,
}) {
  final cited = <String>{
    ?playing,
    for (final b in guide.blocks)
      for (final a in b.audio) a.lecture,
  };
  final starts = <int, ClassStart>{};
  for (final lecture in cited) {
    final first = timelineOf(lecture).entries.firstOrNull;
    if (first == null || starts.containsKey(first.block)) continue;
    final start = classStartAt(data, lecture, durationOfSeconds(first.start));
    if (start != null) starts[first.block] = start;
  }
  return starts;
}
