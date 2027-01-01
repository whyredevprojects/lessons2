/// The lecture-library shell: router, pages and scaffold over `app_core`.
library app_shell;

// Re-exported so apps built on this shell need only this import.
export 'package:app_core/app_core.dart';

export 'src/class_languages.dart';
export 'src/class_links.dart';
export 'src/library_config.dart';
export 'src/opened_links.dart' show openedLinksProvider, opensLinks;
export 'src/router/app_router.dart';
export 'src/router/library_tab.dart' show LibraryTab;
export 'src/widgets/app_menu.dart' show AppMenu;
export 'src/widgets/class_link_host.dart';
export 'src/widgets/privacy_policy_button.dart';
export 'src/widgets/write_to_us.dart';
