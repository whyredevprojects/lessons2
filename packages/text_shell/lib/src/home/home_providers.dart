import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../plugin/plugin_providers.dart';
import '../plugin/text_extension.dart';
import '../providers/text_providers.dart';
import '../text/chapter_lines.dart';
import 'chapter_classes.dart';

part 'home_providers.g.dart';

/// A chapter's contents, as the app's layout sees its structure. Read per
/// row as the contents scroll, so no chapter is parsed before its row is
/// shown. Kept alive like [chapterProvider] (the text is kept anyway, and
/// rows scrolling back in should not flash a loading state).
@Riverpod(keepAlive: true)
Future<ChapterContents> chapterContents(Ref ref, String key) async => ref
    .watch(textLayoutProvider)
    .contentsOf(await ref.watch(chapterProvider(key).future));

/// A chapter's lines in reading order: id → display text (for the opening
/// words and the place last read).
@Riverpod(keepAlive: true)
Future<Map<String, String>> chapterLines(Ref ref, String key) async =>
    chapterLineTexts(await ref.watch(chapterProvider(key).future));

/// The classes aligned to a chapter, or null when none is.
@Riverpod(keepAlive: true)
Future<ChapterClasses?> chapterClasses(Ref ref, String key) async {
  final data = await ref.watch(chapterAlignmentsProvider(key).future);
  return data == null || data.lectures.isEmpty ? null : ChapterClasses.of(data);
}
