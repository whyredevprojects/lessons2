import 'package:go_router/go_router.dart';

import '../pages/favorites_page.dart';

/// The Favorites tab's route, `/favorites`; mount it in its own branch.
GoRoute favoritesRoute() => GoRoute(
  path: '/favorites',
  builder: (context, state) => const FavoritesPage(),
);
