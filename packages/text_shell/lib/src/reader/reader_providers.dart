import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import '../providers/text_playback.dart';
import '../providers/text_providers.dart';
import 'reader_model.dart';

part 'reader_providers.g.dart';

/// A chapter's sections, flattened for display.
@riverpod
Future<List<ReaderSection>> readerSections(Ref ref, String key) async =>
    flattenChapter(await ref.watch(chapterProvider(key).future));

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

/// The class chosen on chapter [key]: the one in the player when it reads
/// this chapter (an index into its lectures), else null. It plays every line
/// it reads; other lines play another class.
@riverpod
int? readerSelectedClass(Ref ref, String key) {
  final index = ref.watch(chapterFollowIndexProvider(key)).value;
  final id = ref.watch(playbackProvider.select((s) => s.currentLecture?.id));
  return index == null || id == null ? null : index.data.lectureIndex(id);
}

/// The teacher picked on chapter [key]: the saved one when it has classes
/// here, else the default teacher, else the first; null when no class is
/// aligned to the chapter.
@riverpod
ChapterSeries? readerTeacher(Ref ref, String key) {
  final index = ref.watch(chapterFollowIndexProvider(key)).value;
  if (index == null) return null;
  final saved = ref.watch(
    textSettingsProvider.select((s) => s.preferredSeriesId),
  );
  return index.data.chooseSeries(saved).series;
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
/// class finishes loading, while the player's still shows the previous
/// class's until the seek lands. A paused class's saved position is where
/// it stopped; a playing one's follows it within a few seconds.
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
