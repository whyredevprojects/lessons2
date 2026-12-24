import 'package:flutter/widgets.dart' show ValueKey;
import 'package:go_router/go_router.dart';

import '../pages/chapter_reader_page.dart';
import '../pages/text_home_page.dart';
import 'text_routes.dart';

/// The book ([TextRoutes]): its home, with each chapter's reader under it.
/// A tab of its own, in this shell or in another one (an app of classes that
/// also shows the text they learn).
GoRoute bookRoute() => GoRoute(
  path: TextRoutes.home,
  builder: (context, state) => const TextHomePage(),
  routes: [
    GoRoute(
      path: ':chapterKey',
      builder: (context, state) {
        final key = state.pathParameters['chapterKey']!;
        return ChapterReaderPage(
          // A chapter is a page of its own: prev/next replaces the route in
          // place, and must not reuse the state.
          key: ValueKey(key),
          chapterKey: key,
          lineId: state.uri.queryParameters['line'],
        );
      },
    ),
  ],
);
