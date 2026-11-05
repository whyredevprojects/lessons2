import 'package:go_router/go_router.dart';

import 'material_route.dart';

/// A shell's [GoRouter]: [routes] opening at [initialLocation], with the
/// Material error page, whose Home button goes to [homeLocation] (the
/// shell's main tab). The provider that builds it disposes it.
GoRouter shellRouter({
  required String initialLocation,
  required String homeLocation,
  required List<RouteBase> routes,
}) {
  // The library's pages open by `push` (navigation_utils); with this the
  // URL (the browser's address bar) follows the pushed page, not the page
  // under it. A process-wide go_router setting, the same for every shell.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  return GoRouter(
    errorPageBuilder: materialErrorPage(homeLocation: homeLocation),
    initialLocation: initialLocation,
    routes: routes,
  );
}
