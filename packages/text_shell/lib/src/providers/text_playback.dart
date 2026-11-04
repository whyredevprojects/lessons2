import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import '../data/text_settings.dart';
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
    final media = lecture.playableMedia;
    if (media == null) return false;
    await _ref
        .read(playbackProvider.notifier)
        .load(lecture, media, startPlaying: playback.isPlaying);
    return true;
  }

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

  /// Lines whose play button plays something other than what the reader
  /// chose: with a class chosen ([selected]), lines that class doesn't read;
  /// else lines [teacher] has no class on. Uses [playLine]'s own ranking, so
  /// the mark always matches what a tap plays.
  Set<String> markedLines(
    ChapterAlignments data, {
    required int? selected,
    required ChapterSeries? teacher,
  }) {
    if (selected == null && teacher == null) return const {};
    final marked = <String>{};
    for (final line in data.lines) {
      if (line.refs.isEmpty) continue;
      final best = _ranked(data, line, teacher?.id, selected).firstOrNull;
      if (best == null) continue;
      final other = selected != null
          ? best.lecture != selected
          : data.lectures[best.lecture].seriesId != teacher!.id;
      if (other) marked.add(line.lineId);
    }
    return marked;
  }

  /// Plays the best class for [lineId] from where it reads that line: the
  /// chosen class ([selectedClass]) when it reads the line, else the chosen
  /// teacher's, then the class already playing, then confidence, then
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
    final teacher = teacherFor(data).series;
    final selected = selectedClass(data);
    final ranked = _ranked(data, line, teacher?.id, selected);
    if (ranked.isEmpty) return null;
    final best = ranked.first;
    final lectureId = data.lectures[best.lecture].id;
    final from = data.playStart(best);
    final start = _duration(from.seekSeconds);
    final offerStart = from.offerStartSeconds == null
        ? null
        : _duration(from.offerStartSeconds!);
    final offerUntil = offerStart == null
        ? null
        : _duration(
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
      // Only a free choice can fall back; a chosen class is the reader's own.
      fellBack:
          selected == null &&
          teacher != null &&
          data.lectures[best.lecture].seriesId != teacher.id,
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
    (Lecture, MediaRepresentation)? toLoad;
    if (!loaded) {
      final Lecture lecture;
      try {
        lecture = await _ref
            .read(contentDataSourceProvider)
            .getLecture(lectureId);
      } on Object {
        return false;
      }
      final media = lecture.playableMedia;
      if (media == null) return false;
      toLoad = (lecture, media);
    }
    if (offer != null) _ref.read(fromStartOfferProvider.notifier).show(offer);
    if (toLoad case (final lecture, final media)) {
      unawaited(player.load(lecture, media, startAt: start));
    } else {
      unawaited(_seekAndPlay(start));
    }
    return true;
  }

  Future<void> _seekAndPlay(Duration at) async {
    final player = _ref.read(playbackProvider.notifier);
    await player.seek(at);
    if (!_ref.read(playbackProvider).isPlaying) await player.play();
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
    final chapters =
        (await ref.read(lectureChaptersProvider.future))[lecture.id] ??
        const <String>[];
    final followed = ref.read(followedChapterProvider);
    final key = chapters.contains(followed) ? followed : chapters.firstOrNull;
    if (key == null) return null;
    final data = await ref.read(chapterAlignmentsProvider(key).future);
    final index = data?.lectureIndex(lecture.id);
    if (data == null || index == null) return ReadingPlace(key);
    final spans = data.lectureSpans(index);
    if (spans.isEmpty) return ReadingPlace(key);
    final t = playback.position.inMicroseconds / Duration.microsecondsPerSecond;
    final span =
        spanAt(spans, t) ??
        spans.lastWhere((s) => s.start <= t, orElse: () => spans.first);
    return ReadingPlace(key, span.keys.firstOrNull);
  }
}

Duration _duration(double seconds) =>
    Duration(microseconds: (seconds * Duration.microsecondsPerSecond).round());

@Riverpod(keepAlive: true)
TextPlayback textPlayback(Ref ref) => TextPlayback(ref);

/// An earlier start offered for the class a line tap played: the class's
/// first line on the chapter comes well after its part on the chapter
/// begins (an intro, or the hand-off from the previous chapter).
@immutable
final class StartOffer {
  const StartOffer({
    required this.lectureId,
    required this.start,
    required this.lineStart,
    required this.until,
  });

  /// The class the offer is for.
  final String lectureId;

  /// Where the offer plays from: 0 for the class's start, else the start of
  /// its part on the chapter.
  final Duration start;

  /// Where the tapped line plays from.
  final Duration lineStart;

  /// Until when the offer stands: once playback is past it, it goes.
  final Duration until;

  /// How much earlier than the line the offer starts.
  Duration get earlier => lineStart - start;

  /// Whether the offer is the class's very start (else the start of its
  /// part on the chapter).
  bool get isClassStart => start == Duration.zero;

  @override
  bool operator ==(Object other) =>
      other is StartOffer &&
      other.lectureId == lectureId &&
      other.start == start &&
      other.lineStart == lineStart &&
      other.until == until;

  @override
  int get hashCode => Object.hash(lectureId, start, lineStart, until);
}

/// The [StartOffer] standing, shown as a button in the player area (the
/// site's "From start of class" button). It goes when taken, on the next
/// line tap, when another class is loaded, or, once playback has reached
/// the line, when playback is past [StartOffer.until] or before the offered
/// start; nothing else times it out.
@Riverpod(keepAlive: true)
class FromStartOffer extends _$FromStartOffer {
  /// Whether playback has reached the line since the offer, so the
  /// position from before the seek to the line doesn't count.
  bool _armed = false;

  @override
  StartOffer? build() {
    ref.listen(playbackProvider, (_, s) => _follow(s));
    return null;
  }

  /// Puts up [offer] (replacing any other) just as its class is asked to
  /// play from the line.
  void show(StartOffer offer) {
    _armed = false;
    state = offer;
  }

  void clear() {
    if (state != null) state = null;
  }

  /// Plays the offered start (the same class, playing) and takes the offer
  /// away.
  Future<void> take() async {
    final offer = state;
    if (offer == null) return;
    clear();
    if (ref.read(playbackProvider).currentLecture?.id != offer.lectureId) {
      return;
    }
    final player = ref.read(playbackProvider.notifier);
    await player.seek(offer.start);
    if (!ref.read(playbackProvider).isPlaying) await player.play();
  }

  void _follow(PlaybackState s) {
    final offer = state;
    if (offer == null) return;
    if (s.currentLecture?.id != offer.lectureId || s.error != null) {
      return clear();
    }
    final pos = s.position;
    if (!_armed) {
      _armed = (pos - offer.lineStart).abs() < const Duration(seconds: 2);
      return;
    }
    if (pos > offer.until || pos < offer.start - const Duration(seconds: 1)) {
      clear();
    }
  }
}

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
  final followed = ref.watch(followedChapterProvider);
  return chapters.contains(followed) ? followed : chapters.firstOrNull;
}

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
