import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import '../data/text_settings.dart';
import '../reader/reader_model.dart';
import 'from_start_offer.dart';
import 'text_providers.dart';

part 'text_playback.g.dart';

/// What [TextPlayback.playLine] did.
final class LinePlayResult {
  const LinePlayResult({
    required this.lectureId,
    required this.start,
    required this.fellBack,
    this.offerStart,
    this.offerUntil,
  });

  /// The class that plays.
  final String lectureId;

  /// Where it plays from.
  final Duration start;

  /// An earlier start to offer ("From start of class"): the line is the
  /// class's first on the chapter and its part on the chapter (an intro, the
  /// hand-off from the previous chapter) begins well before it. Null when
  /// nothing is offered (`playStart` in `shaar_hayichud_data`).
  final Duration? offerStart;

  /// Until when the offer stands: the end of the line's range, at least
  /// 10 s after [start]. Null when nothing is offered.
  final Duration? offerUntil;

  /// True when the reader's teacher ([TextPlayback.teacherOf]) has no class
  /// on this line, so another teacher's class plays (worth telling the
  /// listener). Moving to another class of the same teacher is not a fall
  /// back: which recording reads the line doesn't matter to the listener.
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

  /// The class chosen on [data]'s chapter: the one loaded in the player,
  /// when it reads this chapter (a lecture index), else null (any class).
  int? selectedClass(ChapterAlignments data) {
    final current = _ref.read(playbackProvider).currentLecture;
    return current == null ? null : data.lectureIndex(current.id);
  }

  /// Chooses [lectureId] as the class on [chapterKey]: loads it at its saved
  /// position, playing on when something was playing, else paused. False
  /// when the class is not in the catalog.
  Future<bool> selectClass(String chapterKey, String lectureId) async {
    final playback = _ref.read(playbackProvider);
    _ref.read(followedChapterProvider.notifier).set(chapterKey);
    if (playback.currentLecture?.id == lectureId) return true;
    final Lecture lecture;
    try {
      lecture = await _ref
          .read(contentDataSourceProvider)
          .getLecture(lectureId);
    } on Object {
      return false;
    }
    if (lecture.playableMedia == null) return false;
    await _ref
        .read(playbackProvider.notifier)
        .load(lecture, startPlaying: playback.isPlaying);
    return true;
  }

  /// The teacher whose classes the reader is listening to on [data]'s
  /// chapter: the chosen class's ([selected]) when one is chosen, else
  /// [teacher]. Their classes are one set: a line any of them reads plays
  /// one of them ([playLine] ranks them first), and which recording that is
  /// doesn't matter to the listener.
  String? teacherOf(ChapterAlignments data, int? selected, String? teacher) =>
      selected != null ? data.lectures[selected].seriesId : teacher;

  /// [line]'s refs, best first, for [teacherId] and the chosen class
  /// [selected] (the package's rule; see [playLine]).
  List<ChapterAlignmentsRef> _ranked(
    ChapterAlignments data,
    ChapterAlignmentsLine line,
    String? teacherId,
    int? selected,
  ) => data.playableRefs(
    line,
    RefPreference(seriesId: teacherId, currentLecture: selected),
    selected,
  );

  /// Lines no class of the reader's teacher ([teacherOf]: the chosen class's
  /// teacher, else [teacher]) reads: their play button plays another
  /// teacher, so it is marked. Whether the chosen class itself reads a line
  /// plays no part. Since [playLine] ranks the teacher's classes first, the
  /// mark always matches what a tap plays.
  Set<String> markedLines(
    ChapterAlignments data, {
    required int? selected,
    required ChapterSeries? teacher,
  }) {
    final own = teacherOf(data, selected, teacher?.id);
    if (own == null) return const {};
    return {
      for (final line in data.lines)
        if (line.refs.isNotEmpty &&
            !line.refs.any((r) => data.lectures[r.lecture].seriesId == own))
          line.lineId,
    };
  }

  /// Plays the best class for [lineId] from where it reads that line: the
  /// chosen class ([selectedClass]) when it reads the line, else a class of
  /// the reader's teacher ([teacherOf]), then the class already playing, then confidence, then
  /// catalog order (the site's rule). On the class's first line on the
  /// chapter, a short lead-in before it is played and a longer one (an
  /// intro) is offered ([LinePlayResult.offerStart]; `playStart`, the site's
  /// rule) through [fromStartOfferProvider], which takes the previous offer
  /// away. Returns null when no class reads the line, or the class is not
  /// in the catalog. Like [playLecture], it does not wait for the audio.
  Future<LinePlayResult?> playLine(
    String chapterKey,
    ChapterAlignments data,
    String lineId,
  ) async {
    _ref.read(fromStartOfferProvider.notifier).clear();
    final line = data.lines.where((l) => l.lineId == lineId).firstOrNull;
    if (line == null || line.refs.isEmpty) return null;
    final selected = selectedClass(data);
    final own = teacherOf(data, selected, teacherFor(data).series?.id);
    final ranked = _ranked(data, line, own, selected);
    if (ranked.isEmpty) return null;
    final best = ranked.first;
    final lectureId = data.lectures[best.lecture].id;
    final from = data.playStart(best);
    final start = durationOfSeconds(from.seekSeconds);
    final offerStart = from.offerStartSeconds == null
        ? null
        : durationOfSeconds(from.offerStartSeconds!);
    final offerUntil = offerStart == null
        ? null
        : durationOfSeconds(
            best.endSeconds > best.startSeconds + 10
                ? best.endSeconds
                : best.startSeconds + 10,
          );
    final played = await _play(
      chapterKey,
      lectureId,
      start,
      offer: offerStart == null
          ? null
          : StartOffer(
              lectureId: lectureId,
              start: offerStart,
              lineStart: start,
              until: offerUntil!,
            ),
    );
    if (!played) return null;
    return LinePlayResult(
      lectureId: lectureId,
      start: start,
      offerStart: offerStart,
      offerUntil: offerUntil,
      fellBack: own != null && data.lectures[best.lecture].seriesId != own,
    );
  }

  /// Plays [lectureId] from [start] (seeking when it is already loaded) and
  /// follows [chapterKey]. False when the class is not in the catalog.
  /// Returns once the class is found and asked to play, without waiting for
  /// the audio to load, so what the tap shows comes at once.
  Future<bool> playLecture(
    String chapterKey,
    String lectureId,
    Duration start,
  ) => _play(chapterKey, lectureId, start);

  /// [playLecture], putting up [offer] just as the class is asked to play
  /// (so the offer follows it from its first position).
  Future<bool> _play(
    String chapterKey,
    String lectureId,
    Duration start, {
    StartOffer? offer,
  }) async {
    final player = _ref.read(playbackProvider.notifier);
    final playback = _ref.read(playbackProvider);
    _ref.read(followedChapterProvider.notifier).set(chapterKey);
    // Seek only within a class that is actually loaded: one still loading
    // or one whose load failed is (re)loaded at the new start instead.
    final loaded =
        playback.currentLecture?.id == lectureId &&
        !playback.isLoading &&
        playback.error == null;
    Lecture? toLoad;
    if (!loaded) {
      final Lecture lecture;
      try {
        lecture = await _ref
            .read(contentDataSourceProvider)
            .getLecture(lectureId);
      } on Object {
        return false;
      }
      if (lecture.playableMedia == null) return false;
      toLoad = lecture;
    }
    if (offer != null) _ref.read(fromStartOfferProvider.notifier).show(offer);
    if (toLoad != null) {
      unawaited(player.load(toLoad, startAt: start));
    } else {
      unawaited(player.playFrom(start));
    }
    return true;
  }

  /// Where the playing class is in the text right now: its chapter (see
  /// [playingChapter]) and the line it is on (the current follow-along line,
  /// else the last one it reached, else its first). Null when nothing plays
  /// or the class reads no chapter.
  Future<ReadingPlace?> placeOfPlaying() async {
    final ref = _ref;
    final playback = ref.read(playbackProvider);
    final lecture = playback.currentLecture;
    if (lecture == null) return null;
    final place = await followedAlignment(ref, lecture.id);
    if (place == null) return null;
    final (:key, :data, :index) = place;
    if (data == null || index == null) return ReadingPlace(key);
    return ReadingPlace(key, _lineAt(data, index, playback.position));
  }

  /// Where class [lectureId] is in [data]'s chapter, before it is chosen
  /// there: the line at its position (the player's, when it is the class
  /// loaded; else where it would resume), else the last one it reached
  /// before, else its first. Null when it reads no line here.
  Future<String?> lineOfClass(ChapterAlignments data, String lectureId) async {
    final index = data.lectureIndex(lectureId);
    if (index == null) return null;
    final playback = _ref.read(playbackProvider);
    Duration? at;
    if (playback.currentLecture?.id == lectureId) {
      at = playback.position;
    } else {
      try {
        at = resumePoint(
          await _ref
              .read(userStateDataSourceProvider)
              .getPlaybackPosition(lectureId),
        );
      } on Object {
        // No saved position to go by: its first line.
      }
    }
    return _lineAt(data, index, at ?? Duration.zero);
  }

  /// The line class [index] of [data] is on at [at]: the current
  /// follow-along line, else the last one it reached, else its first; null
  /// when it reads no line here.
  String? _lineAt(ChapterAlignments data, int index, Duration at) {
    final spans = data.lectureSpans(index);
    if (spans.isEmpty) return null;
    final t = at.inMicroseconds / Duration.microsecondsPerSecond;
    final span =
        spanAt(spans, t) ??
        spans.lastWhere((s) => s.start <= t, orElse: () => spans.first);
    return span.keys.firstOrNull;
  }
}

@Riverpod(keepAlive: true)
TextPlayback textPlayback(Ref ref) => TextPlayback(ref);

/// The chapter the playing class is followed in: the followed chapter when
/// the class reads it, else the class's first aligned chapter; null when
/// nothing plays or the class reads no chapter.
@riverpod
String? playingChapter(Ref ref) {
  final lectureId = ref.watch(
    playbackProvider.select((s) => s.currentLecture?.id),
  );
  if (lectureId == null) return null;
  final chapters =
      ref.watch(lectureChaptersProvider).value?[lectureId] ?? const <String>[];
  return chapterFor(chapters, ref.watch(followedChapterProvider));
}
