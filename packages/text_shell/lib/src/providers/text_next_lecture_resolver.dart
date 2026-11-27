import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import 'text_providers.dart';

/// Autoplay next in the text shell: the same series' next class on the
/// chapter where the finished class ends, then stop (the site's rule; it
/// never moves on past that chapter). A class that reads into a second
/// chapter ends there, so it goes on there even when it was followed (or
/// started) in the first. A class with no alignment stops.
class TextNextLectureResolver implements NextLectureResolver {
  TextNextLectureResolver(this._ref);

  final Ref _ref;

  @override
  Future<(Lecture, String?)?> findNext(
    Lecture finished, {
    String? seriesId,
  }) async {
    final place = await endingAlignment(_ref, finished.id);
    if (place == null) return null;
    final next = place.data.nextInSeries(place.index);
    if (next == null) return null;
    try {
      final lecture = await _ref
          .read(contentDataSourceProvider)
          .getLecture(place.data.lectures[next].id);
      return (lecture, null);
    } on Object {
      return null;
    }
  }
}

/// The chapter where [lectureId]'s audio ends: of the chapters it reads, the
/// one with its latest aligned time (the later chapter on a tie), with that
/// chapter's alignments and the class's index in them. Null when the class
/// reads no chapter.
///
/// Not the followed chapter: that is where the listener started the class,
/// and it does not move as the audio reads on into the next chapter.
Future<({String key, ChapterAlignments data, int index})?> endingAlignment(
  Ref ref,
  String lectureId,
) async {
  final chapters =
      (await ref.read(lectureChaptersProvider.future))[lectureId] ??
      const <String>[];
  ({String key, ChapterAlignments data, int index})? best;
  var bestEnd = double.negativeInfinity;
  for (final key in chapters) {
    final data = await ref.read(chapterAlignmentsProvider(key).future);
    final index = data?.lectureIndex(lectureId);
    if (data == null || index == null) continue;
    var end = double.negativeInfinity;
    for (final line in data.lines) {
      for (final r in line.refs) {
        if (r.lecture == index && r.endSeconds > end) end = r.endSeconds;
      }
    }
    if (end >= bestEnd) {
      bestEnd = end;
      best = (key: key, data: data, index: index);
    }
  }
  return best;
}
