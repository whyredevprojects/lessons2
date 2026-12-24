import 'package:go_router/go_router.dart';

import '../pages/settings_page.dart';

/// Where the Settings page lives.
const settingsPath = '/settings';

/// The Settings page, a top-level route beside the shell route, like
/// Downloads: it opens over the shell, and its Close goes to
/// [homeLocation] when there is nothing under it.
GoRoute settingsRoute({String homeLocation = '/'}) => GoRoute(
  path: settingsPath,
  builder: (context, state) => SettingsPage(homeLocation: homeLocation),
);
