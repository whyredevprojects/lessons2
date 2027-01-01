import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:text_shell/text_shell.dart';

import 'library.dart';

/// The app's books ([textLibraryOverrides]).
final textLibraryProvider = Provider<TextLibrary>(
  (ref) => throw UnimplementedError('Pass textLibraryOverrides'),
);

/// How many classes read a chapter, by its key.
typedef ChapterClassCount = int Function(String chapterKey);

final chapterClassCountProvider = Provider<ChapterClassCount>(
  (ref) =>
      (_) => 0,
);

/// The overrides for [library] (which may watch the interface's language, for
/// its names), after `textReaderOverrides`: how chapters are
/// named, and that a book's last chapter doesn't lead into the next book.
///
/// The contents say how many classes read each chapter from [classCount],
/// which the app answers from its catalog (it may watch a filter): opening
/// every chapter's classes to count them would read every book.
List<Override> textLibraryOverrides(
  TextLibrary Function(Ref ref) library, {
  ChapterClassCount Function(Ref ref)? classCount,
}) => [
  textLibraryProvider.overrideWith(library),
  chapterNameProvider.overrideWith((ref) {
    final library = ref.watch(textLibraryProvider);
    return (key, _) => library.fullName(key);
  }),
  chapterMarkProvider.overrideWith((ref) {
    final library = ref.watch(textLibraryProvider);
    return (key, _) => '${library.chapter(key)?.number ?? ''}';
  }),
  chapterBookProvider.overrideWith(
    (ref) => ref.watch(textLibraryProvider).bookBeside,
  ),
  siblingChapterKeysProvider.overrideWith(
    (ref, key) async => ref.watch(textLibraryProvider).chaptersOfBookOf(key),
  ),
  partNameProvider.overrideWith(
    (ref, id) => ref.watch(textLibraryProvider).pathOfNode(id).lastOrNull?.name,
  ),
  partChaptersProvider.overrideWith(
    (ref, id) async => [
      ...?ref.watch(textLibraryProvider).pathOfNode(id).lastOrNull?.chapterKeys,
    ],
  ),
  if (classCount != null) chapterClassCountProvider.overrideWith(classCount),
];
