import 'package:flutter/widgets.dart' show Router, ValueKey;
import 'package:go_router/go_router.dart';

import '../pages/chapter_reader_page.dart';
import 'text_routes.dart';

/// The reader, for another shell to mount under its `/` (an app of classes
/// that also shows their text): the same locations as in this shell
/// ([TextRoutes.chapter]), without the book's home.
///
/// It is opened over the page it belongs to, so going to the next chapter
/// replaces it and Back still returns to that page.
GoRoute chapterReaderRoute() => GoRoute(
  path: '${TextRoutes.home.substring(1)}/:chapterKey',
  builder: (context, state) => chapterReaderPage(
    state,
    // In the browser's history too: `replace` alone adds an entry there.
    openChapter: (context, key) =>
        Router.neglect(context, () => context.replace(TextRoutes.chapter(key))),
  ),
);

/// The reader's page for [state]'s `:chapterKey` and `?line=`.
ChapterReaderPage chapterReaderPage(
  GoRouterState state, {
  OpenChapter openChapter = goToChapter,
}) {
  final key = state.pathParameters['chapterKey']!;
  return ChapterReaderPage(
    // A chapter is a page of its own: prev/next replaces the route in
    // place, and must not reuse the state.
    key: ValueKey(key),
    chapterKey: key,
    lineId: state.uri.queryParameters['line'],
    openChapter: openChapter,
  );
}
