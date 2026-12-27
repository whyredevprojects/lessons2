/// The lecture library's pages and routes, for a shell that offers a
/// teacher's catalog as one of its tabs (the text shell's Classes tab).
///
/// It also carries the player and download chrome every shell uses: the
/// mini player, the download actions and the start-screen dialog.
///
/// Mount [lectureLibraryRoute] in one branch: the pages link to its paths
/// (build links with [LibraryPaths]). [favoritesRoute] is
/// a tab of its own, and so are the app's ([LibraryConfig.tabs]). Mount [downloadsRoute] at the top level, beside
/// the shell route, and [settingsRoute] with it; the shell's scaffold takes
/// the [AppMenu] that opens them. Build the shell's router with [shellRouter].
library;

export 'src/items_action.dart';
export 'src/library_config.dart';
export 'src/pages/favorites_page.dart';
export 'src/reading_settings.dart';
export 'src/router/downloads_route.dart';
export 'src/router/lecture_library_route.dart';
export 'src/router/library_paths.dart';
export 'src/router/library_tab.dart' show LibraryTab, StartTab;
export 'src/router/navigation_utils.dart';
export 'src/router/settings_route.dart';
export 'src/router/shell_router.dart';
export 'src/router/tab_routes.dart';
export 'src/widgets/app_menu.dart' show AppMenu;
export 'src/widgets/download_actions.dart';
export 'src/widgets/hidden_player.dart' show hiddenPlayersProvider;
export 'src/widgets/playback_mini_player.dart' show PlaybackMiniPlayer;
export 'src/widgets/shell_back.dart';
export 'src/widgets/start_screen_dialog.dart' show confirmStartScreen;
