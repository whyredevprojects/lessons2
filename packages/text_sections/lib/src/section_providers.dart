import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:text_shell/text_shell.dart';

import 'sections.dart';

part 'section_providers.g.dart';

/// A chapter's sections, flattened for display.
@riverpod
Future<List<ReaderSection>> readerSections(Ref ref, String key) async =>
    flattenChapter(await ref.watch(chapterProvider(key).future));

/// Whether any chapter of the book has section labels: decides whether the
/// reading options offer to hide them (book-wide, so the option doesn't come
/// and go between chapters). Stops at the first labelled chapter.
///
/// A book with no labels loads every chapter to find that out (with a
/// published source, each also refreshes from the network, and an
/// unreachable chapter waits out its fetch timeout). An app that knows
/// declares it instead (`SectionedTextLayout(hasLabels: ...)`), which
/// overrides this.
@Riverpod(keepAlive: true)
Future<bool> bookHasLabels(Ref ref) async {
  for (final key in await ref.watch(chapterKeysProvider.future)) {
    if (chapterHasLabels(await ref.watch(chapterProvider(key).future))) {
      return true;
    }
  }
  return false;
}
