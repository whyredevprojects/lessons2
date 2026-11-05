import 'package:go_router/go_router.dart';

import '../pages/favorites_page.dart';
import '../pages/progress_page.dart';

/// The Favorites tab's route, `/favorites`; mount it in its own branch.
GoRoute favoritesRoute() => GoRoute(
  path: '/favorites',
  builder: (context, state) => const FavoritesPage(),
);

/// The Progress tab's route, `/progress`; mount it in its own branch.
GoRoute progressRoute() => GoRoute(
  path: '/progress',
  builder: (context, state) => const ProgressPage(),
);
