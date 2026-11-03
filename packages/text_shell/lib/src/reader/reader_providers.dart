import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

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
