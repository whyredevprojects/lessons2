import 'package:go_router/go_router.dart';

import '../pages/favorites_page.dart';
import '../pages/progress_page.dart';
import 'material_route.dart';

/// The Favorites tab's route, `/favorites`; mount it in its own branch.
GoRoute favoritesRoute() => materialRoute(
  path: '/favorites',
  builder: (context, state) => const FavoritesPage(),
);

/// The Progress tab's route, `/progress`; mount it in its own branch.
GoRoute progressRoute() => materialRoute(
  path: '/progress',
  builder: (context, state) => const ProgressPage(),
);
