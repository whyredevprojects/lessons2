import 'package:go_router/go_router.dart';

import '../pages/favorites_page.dart';

/// Where the favorites are, as a tab or as a page of the library.
const favoritesPath = '/favorites';

/// The Favorites tab's name (`LibraryTab.name`), which a listener may have
/// saved as the start screen.
const favoritesTabName = 'favorites';

/// The Favorites route, [favoritesPath]: a tab's, to mount in its own branch,
/// or with [inLibrary] a page under the library's root, over which what is
/// tapped opens.
GoRoute favoritesRoute({bool inLibrary = false}) => GoRoute(
  path: inLibrary ? favoritesPath.substring(1) : favoritesPath,
  builder: (context, state) => FavoritesPage(inLibrary: inLibrary),
);
