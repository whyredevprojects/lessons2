import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../providers/text_providers.dart';
import 'chapter_outline.dart';

part 'home_providers.g.dart';

/// A chapter's outline, derived from its text. Read per row as the contents
/// scroll, so no chapter is parsed before its row is shown. Kept alive like
/// [chapterProvider] (the text is kept anyway, and rows scrolling back in
/// should not flash a loading state).
@Riverpod(keepAlive: true)
Future<ChapterOutline> chapterOutline(Ref ref, String key) async =>
    ChapterOutline.of(await ref.watch(chapterProvider(key).future));

/// The classes aligned to a chapter, or null when none is.
@Riverpod(keepAlive: true)
Future<ChapterClasses?> chapterClasses(Ref ref, String key) async {
  final data = await ref.watch(chapterAlignmentsProvider(key).future);
  return data == null || data.lectures.isEmpty ? null : ChapterClasses.of(data);
}
