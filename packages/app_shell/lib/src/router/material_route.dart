import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// A [GoRoute] whose page is a `package:flutter/material.dart`
/// [MaterialPage]: platform page transitions and predictive back.
///
/// Every shell route is built with this rather than `GoRoute(builder:)`.
/// go_router picks a route's page from the app type, recognising only
/// `package:material_ui`'s `MaterialApp`; the apps build Flutter's own
/// [MaterialApp], so a plain `builder:` route would get a page with no
/// transition. A route with no [builder] only redirects.
GoRoute materialRoute({
  required String path,
  GoRouterWidgetBuilder? builder,
  GoRouterRedirect? redirect,
  List<RouteBase> routes = const <RouteBase>[],
}) => GoRoute(
  path: path,
  redirect: redirect,
  pageBuilder:
      builder == null
          ? null
          : (context, state) => materialPage(state, builder(context, state)),
  routes: routes,
);

/// [child] in a [MaterialPage] keyed and named as go_router names the pages
/// it builds itself.
Page<void> materialPage(GoRouterState state, Widget child) =>
    MaterialPage<void>(
      key: state.pageKey,
      name: state.name ?? state.path,
      arguments: <String, String>{
        ...state.pathParameters,
        ...state.uri.queryParameters,
      },
      // As go_router's own pages; inert unless the app enables state
      // restoration (a restorationScopeId), which the apps don't.
      restorationId: state.pageKey.value,
      child: child,
    );

/// The page for a location no route matches, for `GoRouter.errorPageBuilder`:
/// go_router's own Material error screen, which it no longer shows under
/// Flutter's [MaterialApp] (see [materialRoute]). Its Home button goes to
/// [homeLocation], the shell's main tab.
GoRouterPageBuilder materialErrorPage({String homeLocation = '/'}) =>
    (context, state) =>
        materialPage(state, _ErrorScreen(state.error, homeLocation));

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen(this.error, this.homeLocation);

  final Exception? error;
  final String homeLocation;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Page Not Found')),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          SelectableText(error?.toString() ?? 'page not found'),
          TextButton(
            onPressed: () => context.go(homeLocation),
            child: const Text('Home'),
          ),
        ],
      ),
    ),
  );
}
