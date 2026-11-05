import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';

import '../pages/auto_download_settings_page.dart';
import '../pages/downloads_page.dart';
import 'material_route.dart';

/// Where the Downloads page lives.
const downloadsPath = '/downloads';

/// The automatic-downloads settings, under the Downloads page.
const autoDownloadsPath = '$downloadsPath/automatic';

/// The Downloads page, a top-level route: mount it beside the shell route
/// (not in a branch) so it opens over the shell, full screen, and Back
/// returns to the page and tab it was opened from. Reached any other way
/// (a link, `go`), there is no shell under it: its Close goes to
/// [homeLocation], the shell's main tab. Web has no managed downloads: the
/// path opens [homeLocation] there.
GoRoute downloadsRoute({String homeLocation = '/'}) => materialRoute(
  path: downloadsPath,
  redirect: (context, state) => kIsWeb ? homeLocation : null,
  builder: (context, state) => DownloadsPage(homeLocation: homeLocation),
  routes: [
    materialRoute(
      path: 'automatic',
      builder: (context, state) => const AutoDownloadSettingsPage(),
    ),
  ],
);
