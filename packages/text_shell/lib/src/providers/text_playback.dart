import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import '../data/text_settings.dart';
import '../reader/reader_model.dart';
import '../reader/shiur.dart';
import 'from_start_offer.dart';
import 'text_providers.dart';

part 'text_playback.g.dart';

/// Why what a line tap played is worth a note to the listener.
enum LinePlayNote {
  /// Nothing to say: the chosen class, or another class of the reader's
  /// teacher (which recording reads the line doesn't matter to them).
  none,

  /// The reader's shiur ([teacherInEffect]) doesn't read the line, so
  /// another plays: the same teacher's when one does.
  otherTeacher,

  /// No class is chosen and the saved teacher has no classes on the chapter
  /// at all, so the chapter's default teacher plays.
  teacherNotOnChapter,
}

/// What [TextPlayback.playLine] did: the class that plays and whether to
/// tell the listener.
typedef LinePlayResult = ({String lectureId, LinePlayNote note});

/// The class chosen on [data]'s chapter: the one loaded in the player
/// ([currentLectureId]) when it reads this chapter (a lecture index), else
/// null (any class).
int? chosenClassIn(ChapterAlignments data, String? currentLectureId) =>
    currentLectureId == null ? null : data.lectureIndex(currentLectureId);

/// The teacher whose classes the reader is listening to on [data]'s
/// chapter: the chosen class's ([selected], a lecture index) when one is
/// chosen, else [teacherId]. Their classes are one set: a line any of them
/// reads plays one of them ([TextPlayback.playLine] ranks them first), and
/// which recording that is doesn't matter to the listener.
String? teacherInEffect(
  ChapterAlignments data,
  int? selected,
  String? teacherId,
) => selected != null ? data.lectures[selected].seriesId : teacherId;

/// Lines of [data] that no class of [teacherId] reads: their play button
/// plays another teacher. None when there is no teacher.
Set<String> linesWithoutTeacher(ChapterAlignments data, String? teacherId) {
  if (teacherId == null) return const {};
  return {
    for (final line in data.lines)
      if (line.refs.isNotEmpty &&
          !line.refs.any((r) => data.lectures[r.lecture].seriesId == teacherId))
        line.lineId,
  };
}

/// The class to load when the reader picks teacher [seriesId] on [data]'s
/// chapter: their first class here when another teacher's class is chosen
/// ([selected]), so the lines play the teacher just picked (the site's
/// rule); else null (nothing chosen, or already theirs).
ChapterAlignmentsLecture? classOnTeacherPick(
  ChapterAlignments data,
  int? selected,
  String seriesId,
) {
  if (selected == null || data.lectures[selected].seriesId == seriesId) {
    return null;
  }
  return data.lectures.where((l) => l.seriesId == seriesId).firstOrNull;
}

/// The line class [lecture] (a lecture index) of [data] is on at [at]: its
/// follow-along line there ([followSpans]), else the last one it reached
/// (once the hold past its last line here is over), else its first (before
/// the class's part on this chapter starts); null when it reads no line
/// here.
///
/// The follow-along's own rule, so a class opened at its line (the mini
/// player, the Listening card, a class chosen) finds that line highlighted
/// whenever the follow-along has one.
String? classLineAt(ChapterAlignments data, int lecture, Duration at) {
  final spans = followSpans(data, lecture);
  if (spans.isEmpty) return null;
  final t = secondsOf(at);
  final span =
      spanAt(spans, t) ??
      spans.lastWhere((x) => x.start <= t, orElse: () => spans.first);
  return span.keys.firstOrNull;
}

/// How long a line tap's [StartOffer] on [ref] (a class's first line on
/// [data]'s chapter) stands: until the class reaches its next line on the
/// chapter, and at least [startOfferFloor] past the line's start, so it
/// doesn't go before the reader has noticed it (else, with no next line,
/// until the line's end).
Duration startOfferUntil(ChapterAlignments data, ChapterAlignmentsRef ref) =>
    _offerUntil(data, ref.lecture, ref.startSeconds, ref.endSeconds);

/// [startOfferUntil] for a play of class [lecture] from [at] seconds
/// ([playStartAt]): until the class reaches its next line on the chapter
/// after [at], at least [startOfferFloor] past [at].
Duration startOfferUntilAt(ChapterAlignments data, int lecture, double at) =>
    _offerUntil(data, lecture, at, at);

Duration _offerUntil(
  ChapterAlignments data,
  int lecture,
  double start,
  double end,
) {
  double? next;
  for (final line in data.lines) {
    for (final r in line.refs) {
      if (r.lecture == lecture &&
          r.startSeconds > start &&
          (next == null || r.startSeconds < next)) {
        next = r.startSeconds;
      }
    }
  }
  final until = next ?? end;
  final floor = start + startOfferFloor.inMicroseconds / 1e6;
  return durationOfSeconds(until > floor ? until : floor);
}

/// `playStart`'s rule (the site's, from `shaar_hayichud_data`) for a play
/// of class [lecture] from [at] seconds that the caller knows is the first
/// of the class it shows on [data]'s chapter: a plugin's pane beside the
/// text playing the class's first block there, which can come before or
/// after the class's first line. With the class's part on the chapter
/// ([ChapterAlignmentsLecture.chapterStartSeconds]) starting before [at], a
/// lead-in shorter than [snap] plays from the part's start, and a longer
/// one plays from [at] and offers the part's start; otherwise [at], nothing
/// offered.
({double seekSeconds, double? offerStartSeconds}) playStartAt(
  ChapterAlignments data,
  int lecture,
  double at, {
  double snap = introSnapSeconds,
}) {
  final lectures = data.lectures;
  final part = lecture >= 0 && lecture < lectures.length
      ? lectures[lecture].chapterStartSeconds
      : null;
  if (part == null || part >= at) {
    return (seekSeconds: at, offerStartSeconds: null);
  }
  return at - part < snap
      ? (seekSeconds: part, offerStartSeconds: null)
      : (seekSeconds: at, offerStartSeconds: part);
}

/// The least time a line tap's [StartOffer] stands past the line's start
/// ([startOfferUntil]).
const startOfferFloor = Duration(seconds: 45);

/// Plays classes from the text: the bridge between a chapter's alignment
/// index and app_core's player.
class TextPlayback {
  TextPlayback(this._ref);

  final Ref _ref;

  /// Counts what the reader asked to play (a class chosen, a line tapped),
  /// so a choice still being looked up can tell a later one came first.
  int _requests = 0;

  /// Chooses [lectureId] as the class on [chapterKey]: loads it at its saved
  /// position, playing on when something was playing, else paused. A class
  /// already loaded (or loading) is kept; one whose load failed is loaded
  /// again. A class that stands in another chapter it reads goes to its part
  /// on this one, where the text is open, and its earlier start is offered
  /// ([fromStartOfferProvider]). False when the class is not in the catalog. When the reader
  /// asked for something else while the class was looked up (a line
  /// tapped meanwhile), that later request stands and nothing is loaded.
  Future<bool> selectClass(String chapterKey, String lectureId) async {
    final request = ++_requests;
    final before = _ref.read(playbackProvider);
    _ref.read(followedChapterProvider.notifier).set(chapterKey);
    if (_ref.read(seriesFollowsClassProvider)) {
      unawaited(_rememberShiurOf(chapterKey, lectureId));
    }
    if (before.currentLecture?.id == lectureId && before.error == null) {
      if (before.isLoading) return true;
      final part = await _partOn(chapterKey, lectureId, before.position);
      if (part == null || request != _requests) return true;
      _offer(part);
      await _ref.read(playbackProvider.notifier).seek(part.start);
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
    if (lecture.playableMedia == null) return false;
    final part = await _partOn(chapterKey, lectureId, null);
    if (request != _requests) return true;
    final now = _ref.read(playbackProvider);
    _offer(part);
    await _ref
        .read(playbackProvider.notifier)
        .load(lecture, startAt: part?.start, startPlaying: now.isPlaying);
    return true;
  }

  /// The part of shiur [seriesId] on [data]'s chapter to go on with
  /// ([shiurStart]), by the places saved.
  Future<ChapterAlignmentsLecture?> partToGoOnWith(
    String chapterKey,
    ChapterAlignments data,
    String seriesId,
  ) async {
    final about = await _ref.read(classPartsProvider(chapterKey).future);
    final parts = partsOf(data, seriesId);
    final state = _ref.read(userStateDataSourceProvider);
    final saved = await Future.wait([
      for (final p in parts) state.getPlaybackPosition(p.id),
    ]);
    return shiurStart(data, parts, {
      for (final s in saved.nonNulls) s.lectureId: s,
    }, beside: (id) => about[id]?.beside ?? false)?.part;
  }

  /// Makes the shiur of a class chosen on [chapterKey] the reader's, so the
  /// next chapter opens with it.
  Future<void> _rememberShiurOf(String chapterKey, String lectureId) async {
    final data = await _alignments(chapterKey);
    final index = data?.lectureIndex(lectureId);
    if (data == null || index == null) return;
    final l = data.lectures[index];
    await _ref
        .read(textSettingsProvider.notifier)
        .setPreferredSeries(l.seriesId, teacher: l.teacher);
  }

  /// Where class [lectureId] starts on [chapterKey], and the offer of its
  /// very start, when [at] (null: where it was saved) is not in the chapter
  /// but in another one the class reads. Null when it can stay where it is.
  Future<({Duration start, StartOffer? offer})?> _partOn(
    String chapterKey,
    String lectureId,
    Duration? at,
  ) async {
    final List<String> chapters;
    try {
      chapters =
          (await _ref.read(lectureChaptersProvider.future))[lectureId] ??
          const [];
    } on Object {
      return null;
    }
    if (chapters.length < 2 || !chapters.contains(chapterKey)) return null;
    final data = await _alignments(chapterKey);
    final index = data?.lectureIndex(lectureId);
    if (data == null || index == null) return null;
    final from = data.lectures[index].chapterStartSeconds ?? 0;
    final start = durationOfSeconds(from);
    final position =
        at ??
        resumePoint(
          await _ref
              .read(userStateDataSourceProvider)
              .getPlaybackPosition(lectureId),
        ) ??
        Duration.zero;
    if (position >= start &&
        await chapterAt(lectureId, chapters, position) == chapterKey) {
      return null;
    }
    return (
      start: start,
      offer: start == Duration.zero
          ? null
          : StartOffer(
              lectureId: lectureId,
              start: Duration.zero,
              lineStart: start,
              until: startOfferUntilAt(data, index, from),
            ),
    );
  }

  void _offer(({Duration start, StartOffer? offer})? part) {
    if (part?.offer case final offer?) {
      _ref.read(fromStartOfferProvider.notifier).show(offer);
    }
  }

  /// [line]'s refs, best first, for the shiur [teacherId] and the chosen
  /// class [selected] (the package's rule; see [playLine]); after them, that
  /// teacher's other shiurim come before anyone else's.
  List<ChapterAlignmentsRef> _ranked(
    ChapterAlignments data,
    ChapterAlignmentsLine line,
    String? teacherId,
    int? selected,
  ) {
    final refs = data.playableRefs(
      line,
      RefPreference(seriesId: teacherId, currentLecture: selected),
      selected,
    );
    final teacher = data.series
        .where((s) => s.id == teacherId)
        .firstOrNull
        ?.teacher;
    if (teacher == null) return refs;
    int rank(ChapterAlignmentsRef r) {
      final l = data.lectures[r.lecture];
      return r.lecture == selected || l.seriesId == teacherId
          ? 0
          : l.teacher == teacher
          ? 1
          : 2;
    }

    return [for (var at = 0; at < 3; at++) ...refs.where((r) => rank(r) == at)];
  }

  /// Plays the best class for [lineId] from where it reads that line: the
  /// chosen class (the one loaded) when it reads the line, else a class of
  /// the reader's teacher ([teacherInEffect]), then confidence, then catalog
  /// order (the site's rule, `playableRefs`). On the class's first line on
  /// the chapter, a short lead-in before it is played and a longer one (an
  /// intro) is offered (`playStart`, the site's rule) through
  /// [fromStartOfferProvider], which takes the previous offer away. Returns
  /// null when no class reads the line, or the class is not in the catalog.
  /// Like [playLecture], it does not wait for the audio.
  Future<LinePlayResult?> playLine(
    String chapterKey,
    ChapterAlignments data,
    String lineId,
  ) async {
    _ref.read(fromStartOfferProvider.notifier).clear();
    final line = data.lines.where((l) => l.lineId == lineId).firstOrNull;
    if (line == null || line.refs.isEmpty) return null;
    final selected = chosenClassIn(
      data,
      _ref.read(playbackProvider).currentLecture?.id,
    );
    final settings = _ref.read(textSettingsProvider);
    final teacher = data.chooseSeries(
      settings.preferredSeriesId,
      savedTeacher: settings.preferredTeacher ?? settings.preferredSeriesId,
    );
    final own = teacherInEffect(data, selected, teacher.series?.id);
    final ranked = _ranked(data, line, own, selected);
    if (ranked.isEmpty) return null;
    final best = ranked.first;
    final lectureId = data.lectures[best.lecture].id;
    final from = data.playStart(best);
    final start = durationOfSeconds(from.seekSeconds);
    final offerStart = from.offerStartSeconds == null
        ? null
        : durationOfSeconds(from.offerStartSeconds!);
    final offerUntil = offerStart == null ? null : startOfferUntil(data, best);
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
    final note = own != null && data.lectures[best.lecture].seriesId != own
        ? LinePlayNote.otherTeacher
        : selected == null && teacher.fellBack
        ? LinePlayNote.teacherNotOnChapter
        : LinePlayNote.none;
    return (lectureId: lectureId, note: note);
  }

  /// Plays [lectureId] from [at], the first of the class that a plugin
  /// shows on [data]'s chapter ([playStartAt]): a short lead-in before it
  /// is played, and a longer one (an intro) is offered through
  /// [fromStartOfferProvider] as on a class's first line, standing until
  /// the class reaches its next line after [at] ([startOfferUntilAt]).
  /// A class that doesn't read the chapter plays from [at]. False when the
  /// class is not in the catalog. Like [playLecture], it does not wait for
  /// the audio.
  Future<bool> playFirstAt(
    String chapterKey,
    ChapterAlignments data,
    String lectureId,
    Duration at,
  ) {
    _ref.read(fromStartOfferProvider.notifier).clear();
    final lecture = data.lectureIndex(lectureId);
    if (lecture == null) return _play(chapterKey, lectureId, at);
    final from = playStartAt(data, lecture, secondsOf(at));
    final start = durationOfSeconds(from.seekSeconds);
    final offer = from.offerStartSeconds;
    return _play(
      chapterKey,
      lectureId,
      start,
      offer: offer == null
          ? null
          : StartOffer(
              lectureId: lectureId,
              start: durationOfSeconds(offer),
              lineStart: start,
              until: startOfferUntilAt(data, lecture, from.seekSeconds),
            ),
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
    _requests++;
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

  /// What [chapterAt] found, by class and position: finding it can mean
  /// opening several chapters.
  final _chapterAt = <(String, Duration), String>{};

  /// The chapter class [lectureId] is on at [position], of those it reads
  /// ([chapters], at least one): the one with the last line it reached, else
  /// the one it reads first. A chapter it reads no line of counts from where
  /// the class comes to it.
  Future<String> chapterAt(
    String lectureId,
    List<String> chapters,
    Duration position,
  ) async {
    if (chapters.length == 1) return chapters.first;
    if (_chapterAt[(lectureId, position)] case final known?) return known;
    final t = secondsOf(position);
    var best = chapters.first;
    var reached = double.negativeInfinity;
    var first = double.infinity;
    var complete = true;
    for (final key in chapters) {
      final data = await _alignments(key);
      final index = data?.lectureIndex(lectureId);
      if (data == null || index == null) {
        complete = false;
        continue;
      }
      final read = [
        for (final line in data.lines)
          for (final r in line.refs)
            if (r.lecture == index) r.startSeconds,
      ];
      for (final start
          in read.isEmpty
              ? [data.lectures[index].chapterStartSeconds ?? 0.0]
              : read) {
        if (start <= t && start > reached) {
          reached = start;
          best = key;
        } else if (!reached.isFinite && start < first) {
          first = start;
          best = key;
        }
      }
    }
    if (complete) _chapterAt[(lectureId, position)] = best;
    return best;
  }

  /// [key]'s alignments from the source itself, since an app may leave
  /// classes out of [chapterAlignmentsProvider] (by language, say); from
  /// that provider when the app has them only there. Null when they can't be
  /// read: a class's place is then its chapter's start.
  Future<ChapterAlignments?> _alignments(String key) async {
    try {
      return await _ref.read(textSourceProvider).chapterAlignments(key) ??
          await _ref.read(chapterAlignmentsProvider(key).future);
    } on Object {
      return null;
    }
  }

  /// Picks up class [lectureId] again on [chapterKey], as [selectClass]
  /// does, and returns the place to open: where it stopped. Doesn't wait
  /// for the audio. Null when the reader asked for something else while the
  /// place was looked up; that stands, and nothing is loaded.
  Future<ReadingPlace?> resumeClass(String chapterKey, String lectureId) async {
    final request = ++_requests;
    final playback = _ref.read(playbackProvider);
    // One still loading isn't at its own position yet.
    final position =
        playback.currentLecture?.id == lectureId && !playback.isLoading
        ? playback.position
        : (await _ref
                      .read(userStateDataSourceProvider)
                      .getPlaybackPosition(lectureId))
                  ?.position ??
              Duration.zero;
    final data = await _alignments(chapterKey);
    if (request != _requests) return null;
    unawaited(selectClass(chapterKey, lectureId));
    final index = data?.lectureIndex(lectureId);
    return ReadingPlace(
      chapterKey,
      data == null || index == null ? null : classLineAt(data, index, position),
    );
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
    return ReadingPlace(key, classLineAt(data, index, playback.position));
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
