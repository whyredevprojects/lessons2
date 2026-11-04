/// The lecture library's pages and routes, for a shell that offers a
/// teacher's catalog as one of its tabs (the text shell's Classes tab).
///
/// Mount [lectureLibraryRoute] in one branch: the pages link to its paths.
/// Mount [downloadsRoute] at the top level, beside the shell route.
library;

export 'src/pages/favorites_page.dart';
export 'src/pages/progress_page.dart';
export 'src/router/downloads_route.dart';
export 'src/router/lecture_library_route.dart';
export 'src/router/navigation_utils.dart';
export 'src/widgets/download_actions.dart';
export 'src/widgets/main_scaffold.dart'
    show PlaybackMiniPlayer, confirmStartScreen;
