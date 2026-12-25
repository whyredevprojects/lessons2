import 'package:go_router/go_router.dart';
import 'package:text_shell/text_shell.dart';

import 'contents_page.dart';
import 'library_home_page.dart';

/// The library ([TextRoutes.home]): its books, with the pages of their
/// contents and each chapter's reader. A tab of an app, as `bookRoute` is.
GoRoute libraryRoute() => bookRoute(
  home: const LibraryHomePage(),
  routes: [
    GoRoute(
      path: 'in/:nodeId',
      builder: (context, state) =>
          ContentsPage(nodeId: state.pathParameters['nodeId']!),
    ),
  ],
);

/// The page of a book, or of a part of one.
String contentsLocation(String nodeId) =>
    '${TextRoutes.home}/in/${Uri.encodeComponent(nodeId)}';
