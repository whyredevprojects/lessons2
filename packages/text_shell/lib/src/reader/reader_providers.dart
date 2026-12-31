import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart' show PlaybackPositionItem;
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import '../data/line_words.dart';
import '../providers/text_playback.dart';
import '../providers/text_providers.dart';
import 'reader_model.dart';
import 'shiur.dart';

part 'reader_providers.g.dart';

/// A chapter's alignment index prepared for the reader; null when no class
/// is aligned to it.
@riverpod
Future<ChapterFollowIndex?> chapterFollowIndex(Ref ref, String key) async {
  final data = await ref.watch(chapterAlignmentsProvider(key).future);
  return data == null ? null : ChapterFollowIndex(data);
}

/// The follow-along span (current line ids) of the class in the player on
/// chapter [key], or null when none is current.
///
/// Notifies only when the span changes, not on every position tick: the
/// position is reduced to its span inside the `select`, and [spanAt]
/// returns the same [Span] instance while the position stays in it.
@riverpod
Span? readerCurrentSpan(Ref ref, String key) {
  final index = ref.watch(chapterFollowIndexProvider(key)).value;
  if (index == null) return null;
  final spans = index.spansFor(
    ref.watch(playbackProvider.select((s) => s.currentLecture?.id)),
  );
  if (spans == null) return null;
  return ref.watch(
    playbackProvider.select((s) => spanAt(spans, secondsOf(s.position))),
  );
}

/// The span the reader follows on chapter [key]: [readerCurrentSpan] with
/// follow along on, else null.
@riverpod
Span? readerFollowedSpan(Ref ref, String key) =>
    ref.watch(textSettingsProvider.select((s) => s.followAlong))
    ? ref.watch(readerCurrentSpanProvider(key))
    : null;

/// The words the class in the player last started to read of the followed
/// line on chapter [key] ([chapterWords]): they stay current until it reads
/// others, as a line does. Null when nothing is followed, before the line's
/// first words, or when the data doesn't say.
@riverpod
LineWords? readerFollowedWords(Ref ref, String key) {
  final span = ref.watch(readerFollowedSpanProvider(key));
  if (span == null) return null;
  final words = ref.watch(readerClassWordsProvider(key));
  if (words.isEmpty) return null;
  return ref.watch(
    playbackProvider.select((s) {
      final at = wordsAt(words, secondsOf(s.position));
      return at != null && span.keys.contains(at.lineId) ? at : null;
    }),
  );
}

/// Every reading of words on chapter [key] by the class in the player.
@riverpod
List<LineWords> readerClassWords(Ref ref, String key) {
  final id = ref.watch(playbackProvider.select((s) => s.currentLecture?.id));
  return ref.watch(chapterWordsProvider(key)).value?[id] ?? const [];
}

/// The class chosen on chapter [key] ([chosenClassIn]): the one in the
/// player when it reads this chapter (an index into its lectures), else
/// null. It plays every line it reads; other lines play another class of
/// its teacher when one reads them.
@riverpod
int? readerSelectedClass(Ref ref, String key) {
  final index = ref.watch(chapterFollowIndexProvider(key)).value;
  final id = ref.watch(playbackProvider.select((s) => s.currentLecture?.id));
  return index == null ? null : chosenClassIn(index.data, id);
}

/// The teacher picked on chapter [key]: the saved series when it has
/// classes here, else another series of its teacher here, else the default
/// teacher, else the first; null when no class is aligned to the chapter.
/// With [seriesFollowsClass], the chosen class's teacher comes before all.
@riverpod
ChapterSeries? readerTeacher(Ref ref, String key) {
  final index = ref.watch(chapterFollowIndexProvider(key)).value;
  if (index == null) return null;
  if (ref.watch(seriesFollowsClassProvider)) {
    if (ref.watch(readerSelectedClassProvider(key)) case final selected?) {
      final own = index.data.lectures[selected].seriesId;
      return index.data.series.firstWhere((s) => s.id == own);
    }
  }
  final saved = ref.watch(
    textSettingsProvider.select(
      (s) => (id: s.preferredSeriesId, teacher: s.preferredTeacher),
    ),
  );
  return index.data
      .chooseSeries(saved.id, savedTeacher: saved.teacher ?? saved.id)
      .series;
}

/// Lines of chapter [key] whose play button plays another teacher than the
/// reader's ([teacherInEffect]: the chosen class's teacher, else the one
/// picked), so it is marked. Whether the chosen class itself reads a line
/// plays no part.
@riverpod
Set<String> readerMarkedLines(Ref ref, String key) {
  final index = ref.watch(chapterFollowIndexProvider(key)).value;
  if (index == null) return const {};
  final own = teacherInEffect(
    index.data,
    ref.watch(readerSelectedClassProvider(key)),
    ref.watch(readerTeacherProvider(key))?.id,
  );
  return linesWithoutTeacher(index.data, own);
}

/// Where the chosen class on chapter [key] stands in its text: the line at
/// its saved position (where it resumes; [resumePoint], as the player
/// loads it), else its first. Null while that position is still being
/// read, or with no class chosen.
///
/// Goes by the saved position, not the player's: it is known before the
/// class finishes loading, while the player's is unknown until its start is
/// in place. A paused class's saved position is where it stopped; a playing
/// one's trails it by up to the save interval (a few seconds).
@riverpod
String? readerChosenClassLine(Ref ref, String key) {
  final index = ref.watch(chapterFollowIndexProvider(key)).value;
  final selected = ref.watch(readerSelectedClassProvider(key));
  if (index == null || selected == null) return null;
  final saved = ref.watch(
    playbackPositionProvider(index.data.lectures[selected].id),
  );
  if (!saved.hasValue && !saved.hasError) return null;
  return classLineAt(
    index.data,
    selected,
    resumePoint(saved.value) ?? Duration.zero,
  );
}

/// Where a class starts on a chapter, before its first line there: offered
/// on that line ([readerClassStarts]).
@immutable
final class ClassStart {
  const ClassStart({
    required this.lectureId,
    required this.start,
    required this.earlier,
  });

  /// The class.
  final String lectureId;

  /// Where it plays from: 0 for the class's start, else the start of its
  /// part on the chapter (a tape that reads two chapters).
  final Duration start;

  /// How long before its first line here that is.
  final Duration earlier;

  /// Whether [start] is the class's very start (else its part's start).
  bool get isClassStart => start == Duration.zero;

  @override
  bool operator ==(Object other) =>
      other is ClassStart &&
      other.lectureId == lectureId &&
      other.start == start &&
      other.earlier == earlier;

  @override
  int get hashCode => Object.hash(lectureId, start, earlier);

  @override
  String toString() => 'ClassStart($lectureId, $start, $earlier)';
}

/// The classes of the reader's teacher ([teacherInEffect], as a line tap
/// plays them) that talk a while before their first line on [data]'s
/// chapter (an intro, a recap, the hand-off from the previous chapter), by
/// that first line's id. Only where `playStart` (the site's rule) offers
/// the earlier start: a short lead-in is played from the line anyway, and
/// a hand-set chapter start is respected. The chosen class ([selected])
/// comes first when two classes start on the same line.
Map<String, ClassStart> classStartsOn(
  ChapterAlignments data,
  int? selected,
  String? teacherId,
) {
  final own = teacherInEffect(data, selected, teacherId);
  if (own == null) return const {};
  final first = <int, (String, ChapterAlignmentsRef)>{};
  for (final line in data.lines) {
    for (final r in line.refs) {
      if (data.lectures[r.lecture].seriesId != own) continue;
      final best = first[r.lecture];
      if (best == null || r.startSeconds < best.$2.startSeconds) {
        first[r.lecture] = (line.lineId, r);
      }
    }
  }
  final order = [
    if (selected != null && first.containsKey(selected)) selected,
    for (final i in first.keys.toList()..sort())
      if (i != selected) i,
  ];
  final starts = <String, ClassStart>{};
  for (final i in order) {
    final (lineId, ref) = first[i]!;
    final offer = data.playStart(ref).offerStartSeconds;
    if (offer == null) continue;
    final start = durationOfSeconds(offer);
    starts.putIfAbsent(
      lineId,
      () => ClassStart(
        lectureId: data.lectures[i].id,
        start: start,
        earlier: durationOfSeconds(ref.startSeconds) - start,
      ),
    );
  }
  return starts;
}

/// Where class [lectureId] starts on [data]'s chapter when the first of it
/// that a plugin shows there is at [first] (its first block in a pane
/// beside the text), for the plugin's own "Start of class" row: only where
/// `playStartAt` (the text's rule) offers the earlier start, as
/// [classStartsOn] does for a class's first line. Null when it doesn't (a
/// short lead-in, which a play from [first] plays anyway, no earlier start,
/// or a class that doesn't read the chapter).
ClassStart? classStartAt(
  ChapterAlignments data,
  String lectureId,
  Duration first,
) {
  final lecture = data.lectureIndex(lectureId);
  if (lecture == null) return null;
  final offer = playStartAt(data, lecture, secondsOf(first)).offerStartSeconds;
  if (offer == null) return null;
  final start = durationOfSeconds(offer);
  return ClassStart(lectureId: lectureId, start: start, earlier: first - start);
}

/// [classStartsOn] for chapter [key]: the reader's teacher's classes that
/// start well before their first line here, by that line's id, so the line
/// offers the class's start.
@riverpod
Map<String, ClassStart> readerClassStarts(Ref ref, String key) {
  final index = ref.watch(chapterFollowIndexProvider(key)).value;
  if (index == null) return const {};
  return classStartsOn(
    index.data,
    ref.watch(readerSelectedClassProvider(key)),
    ref.watch(readerTeacherProvider(key))?.id,
  );
}

/// Where the reader's shiur on chapter [key] is started or gone on with
/// ([shiurStart]): the place of the class in the player when it is one of its
/// parts, paused. Null while one plays (the player pauses it), while the
/// places are being read, and with no shiur.
@riverpod
ShiurStart? readerShiurStart(Ref ref, String key) {
  final index = ref.watch(chapterFollowIndexProvider(key)).value;
  final shiur = ref.watch(readerTeacherProvider(key));
  if (index == null || shiur == null) return null;
  final parts = partsOf(index.data, shiur.id);
  final loaded = ref.watch(
    playbackProvider.select(
      (s) => (
        id: s.currentLecture?.id,
        plays: s.isPlaying || s.isLoading,
        // Not each tick of one that plays.
        at: s.isPlaying || s.isLoading ? null : s.position,
      ),
    ),
  );
  final part = parts.where((p) => p.id == loaded.id).firstOrNull;
  if (part != null && loaded.plays) return null;
  final chapters = ref.watch(lectureChaptersProvider).value ?? const {};
  final saved = <String, PlaybackPositionItem>{};
  for (final p in parts) {
    final place = ref.watch(playbackPositionProvider(p.id));
    if (!place.hasValue && !place.hasError) return null;
    if (place.value case final item?) saved[p.id] = item;
  }
  if (part != null && loaded.at != null) {
    final item = PlaybackPositionItem(
      lectureId: part.id,
      position: loaded.at!,
      duration: durationOfSeconds(part.durationSeconds ?? 0),
      // The one in the player is the one heard last.
      updatedAt: DateTime.utc(9999),
    );
    final start = durationOfSeconds(part.chapterStartSeconds ?? 0);
    // Chosen, and not begun here yet: this part, not the first.
    if (item.position <= start) return ShiurStart(part, start, resumes: false);
    saved[part.id] = item;
  }
  final about = ref.watch(classPartsProvider(key)).value ?? const {};
  double startOn(ChapterAlignments data, String id) =>
      switch (data.lectureIndex(id)) {
        final i? => data.lectures[i].chapterStartSeconds ?? 0,
        null => 0,
      };
  // The first chapter the class comes to after this one.
  Duration? leaves(String id) {
    final here = startOn(index.data, id);
    double? next;
    for (final other in chapters[id] ?? const <String>[]) {
      final data = ref.watch(chapterAlignmentsProvider(other)).value;
      if (data == null) continue;
      final start = startOn(data, id);
      if (start > here && start < (next ?? double.infinity)) next = start;
    }
    return next == null ? null : durationOfSeconds(next);
  }

  return shiurStart(
    index.data,
    parts,
    saved,
    beside: (id) => about[id]?.beside ?? false,
    on: (id) => (chapters[id]?.length ?? 0) > 1,
    leaves: leaves,
  );
}

/// What the reader's class picker shows on chapter [key]: the teacher, the
/// chosen class, the classes offered (the teacher's on this chapter, plus
/// the chosen one when it is another teacher's, played from elsewhere) and
/// how many of those are the teacher's own.
@riverpod
ReaderClassChoice readerClassChoice(Ref ref, String key) {
  final index = ref.watch(chapterFollowIndexProvider(key)).value;
  final teacher = ref.watch(readerTeacherProvider(key));
  final selected = ref.watch(readerSelectedClassProvider(key));
  if (index == null) {
    return (teacher: teacher, chosen: null, classes: const [], own: const []);
  }
  final chosen = selected == null ? null : index.data.lectures[selected];
  final own = [
    for (final l in index.data.lectures)
      if (l.seriesId == teacher?.id) l,
  ];
  return (
    teacher: teacher,
    chosen: chosen,
    classes: [
      for (final l in index.data.lectures)
        if (l.seriesId == teacher?.id || l.id == chosen?.id) l,
    ],
    own: own,
  );
}

/// See [readerClassChoice]: [own] is the teacher's classes on the chapter.
typedef ReaderClassChoice = ({
  ChapterSeries? teacher,
  ChapterAlignmentsLecture? chosen,
  List<ChapterAlignmentsLecture> classes,
  List<ChapterAlignmentsLecture> own,
});
