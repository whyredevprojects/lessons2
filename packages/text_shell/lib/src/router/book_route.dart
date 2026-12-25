import 'package:flutter/widgets.dart' show ValueKey, Widget;
import 'package:go_router/go_router.dart';

import '../pages/chapter_reader_page.dart';
import '../pages/text_home_page.dart';
import 'text_routes.dart';

/// The book ([TextRoutes]): its home, with each chapter's reader under it.
/// A tab of its own, in this shell or in another one (an app of classes that
/// also shows the text they learn).
///
/// An app of several books puts its own [home] in place of the one book's
/// contents, with its other pages ([routes], relative to the home) beside
/// the chapters.
GoRoute bookRoute({
  Widget home = const TextHomePage(),
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: TextRoutes.home,
  builder: (context, state) => home,
  routes: [
    ...routes,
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
