import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import 'text_providers.dart';

part 'text_playback.g.dart';

/// What [TextPlayback.playLine] did.
final class LinePlayResult {
  const LinePlayResult({
    required this.lectureId,
    required this.start,
    required this.fellBack,
  });

  /// The class that plays.
  final String lectureId;

  /// Where it plays from.
  final Duration start;

  /// True when the chosen teacher has no class on this line, so another
  /// teacher's class plays (worth telling the listener).
  final bool fellBack;
}

/// Plays classes from the text: the bridge between a chapter's alignment
/// index and app_core's player.
class TextPlayback {
  TextPlayback(this._ref);

  final Ref _ref;

  /// The teacher to prefer on [data]'s chapter: the saved one when it has
  /// classes here, else the default teacher, else the first.
  ({ChapterSeries? series, bool fellBack}) teacherFor(ChapterAlignments data) =>
      data.chooseSeries(_ref.read(textSettingsProvider).preferredSeriesId);

  /// Plays the best class for [lineId] from where it reads that line: the
  /// chosen teacher's first, then the class already playing, then
  /// confidence, then catalog order (the site's rule). Returns null when no
  /// class reads the line, or the class is not in the catalog.
  Future<LinePlayResult?> playLine(
    String chapterKey,
    ChapterAlignments data,
    String lineId,
  ) async {
    final line = data.lines.where((l) => l.lineId == lineId).firstOrNull;
    if (line == null || line.refs.isEmpty) return null;
    final teacher = teacherFor(data).series;
    final current = _ref.read(playbackProvider).currentLecture;
    final ranked = data.rankRefs(
      line,
      RefPreference(
        seriesId: teacher?.id,
        currentLecture: current == null ? null : data.lectureIndex(current.id),
      ),
    );
    final best = ranked.first;
    final lectureId = data.lectures[best.lecture].id;
    final start = Duration(
      microseconds: (best.startSeconds * Duration.microsecondsPerSecond)
          .round(),
    );
    final played = await playLecture(chapterKey, lectureId, start);
    if (!played) return null;
    return LinePlayResult(
      lectureId: lectureId,
      start: start,
      fellBack:
          teacher != null && data.lectures[best.lecture].seriesId != teacher.id,
    );
  }

  /// Plays [lectureId] from [start] (seeking when it is already loaded) and
  /// follows [chapterKey]. False when the class is not in the catalog.
  Future<bool> playLecture(
    String chapterKey,
    String lectureId,
    Duration start,
  ) async {
    final player = _ref.read(playbackProvider.notifier);
    final current = _ref.read(playbackProvider).currentLecture;
    _ref.read(followedChapterProvider.notifier).set(chapterKey);
    if (current?.id == lectureId) {
      await player.seek(start);
      if (!_ref.read(playbackProvider).isPlaying) await player.play();
      return true;
    }
    final Lecture lecture;
    try {
      lecture = await _ref
          .read(contentDataSourceProvider)
          .getLecture(lectureId);
    } on Object {
      return false;
    }
    if (lecture.representations.isEmpty) return false;
    await player.load(lecture, lecture.representations.first, startAt: start);
    return true;
  }
}

@Riverpod(keepAlive: true)
TextPlayback textPlayback(Ref ref) => TextPlayback(ref);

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
    final followed = _ref.read(followedChapterProvider);
    final key = chapters.contains(followed) ? followed : chapters.firstOrNull;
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
