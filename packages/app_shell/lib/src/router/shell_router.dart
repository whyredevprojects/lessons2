import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'web_history.dart';

/// A shell's [GoRouter]: [routes] opening at [initialLocation], with an
/// error page whose Home button goes to [homeLocation] (the shell's main
/// tab). The provider that builds it disposes it. On the web the app's own
/// Back follows the browser's history ([WebBackHistory]).
GoRouter shellRouter({
  required String initialLocation,
  required String homeLocation,
  required List<RouteBase> routes,
}) {
  // The library's pages open by `push` (navigation_utils); with this the
  // URL (the browser's address bar) follows the pushed page, not the page
  // under it. A process-wide go_router setting, the same for every shell.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  final router = GoRouter(
    errorBuilder: (context, state) => _ErrorScreen(state.error, homeLocation),
    initialLocation: initialLocation,
    routes: routes,
  );
  // On the web, the app's Back goes back through the browser's history.
  WebBackHistory.attach(router);
  return router;
}

/// go_router's Material error screen, except that Home goes to the shell's
/// [homeLocation] rather than to `/` (in the text shell `/` is the Classes
/// tab, not the text).
class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen(this.error, this.homeLocation);

  final Exception? error;
  final String homeLocation;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.pageNotFound)),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          SelectableText(error?.toString() ?? context.l10n.pageNotFound),
          TextButton(
            onPressed: () => context.go(homeLocation),
            child: Text(context.l10n.home),
          ),
        ],
      ),
    ),
  );
}
