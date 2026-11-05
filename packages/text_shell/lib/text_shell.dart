/// The text-library shell: a book's text first, classes attached to its
/// lines, the lecture library as a secondary tab.
///
/// An app overrides [textSourceProvider] (and, to persist preferences,
/// [textSettingsStoreProvider]) with [textShellOverrides], and hands
/// [textRouterProvider] to `MaterialApp.router`.
library;

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/misc.dart';

import 'src/data/text_settings.dart';
import 'src/data/text_source.dart';
import 'src/providers/text_next_lecture_resolver.dart';
import 'src/providers/text_providers.dart';
import 'src/text/fonts.dart';

export 'src/data/published_text_source.dart';
export 'src/data/text_settings.dart';
export 'src/data/text_source.dart';
export 'src/providers/from_start_offer.dart';
export 'src/providers/text_next_lecture_resolver.dart';
export 'src/providers/text_playback.dart';
export 'src/providers/text_providers.dart';
export 'src/router/text_router.dart';
export 'src/router/text_routes.dart';
export 'src/router/text_tabs.dart';
export 'src/reader/reader_colors.dart' show ReaderColors;
export 'src/text/fonts.dart' show textShellTextTheme;
export 'src/text/text_shell_theme.dart';

/// The overrides an app on this shell passes to its `ProviderScope`, next to
/// app_core's two infrastructure overrides: the book, where preferences
/// persist, the title, and autoplay's within-the-chapter rule. Also lists the
/// shell's fonts' licenses on the app's licenses page.
List<Override> textShellOverrides({
  required TextSource source,
  TextSettingsStore? settings,
  required String title,
}) {
  registerFontLicenses();
  return [
    textSourceProvider.overrideWithValue(source),
    if (settings != null) textSettingsStoreProvider.overrideWithValue(settings),
    textShellTitleProvider.overrideWithValue(title),
    nextLectureResolverProvider.overrideWith(TextNextLectureResolver.new),
  ];
}
