import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import 'text_providers.dart';

/// Autoplay next in the text shell: the same teacher's next class on the
/// followed chapter, then stop (the site's rule; it never moves on to the
/// next chapter). A class played from elsewhere falls back to its first
/// aligned chapter; one with no alignment stops.
class TextNextLectureResolver implements NextLectureResolver {
  TextNextLectureResolver(this._ref);

  final Ref _ref;

  @override
  Future<(Lecture, String?)?> findNext(
    Lecture finished, {
    String? seriesId,
  }) async {
    final chapters =
        (await _ref.read(lectureChaptersProvider.future))[finished.id] ??
        const <String>[];
    final key = chapterFor(chapters, _ref.read(followedChapterProvider));
    if (key == null) return null;
    final data = await _ref.read(chapterAlignmentsProvider(key).future);
    final index = data?.lectureIndex(finished.id);
    if (data == null || index == null) return null;
    final next = data.nextInSeries(index);
    if (next == null) return null;
    try {
      final lecture = await _ref
          .read(contentDataSourceProvider)
          .getLecture(data.lectures[next].id);
      return (lecture, null);
    } on Object {
      return null;
    }
  }
}
