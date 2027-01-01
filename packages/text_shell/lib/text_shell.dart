/// The text-library shell: a book's text first, classes attached to its
/// lines, the lecture library as a secondary tab.
///
/// An app overrides [textSourceProvider] (and, to persist preferences,
/// [textSettingsStoreProvider]) with [textShellOverrides], and hands
/// [textRouterProvider] to `MaterialApp.router`. How the text is arranged,
/// and what else the reader shows, comes from the extensions it passes
/// there (`text_shell_plugin.dart`).
library;

import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart' show readingSettingsProvider;
import 'package:flutter_riverpod/misc.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart' show Widget;

import 'src/data/text_settings.dart';
import 'src/data/text_source.dart';
import 'src/plugin/plugin_providers.dart';
import 'src/plugin/text_extension.dart';
import 'src/plugin/text_pref.dart';
import 'src/plugin/plain_text_layout.dart';
import 'src/providers/text_next_lecture_resolver.dart';
import 'src/providers/text_providers.dart';
import 'src/text/fonts.dart';

export 'src/data/line_words.dart';
export 'src/data/published_text_source.dart';
export 'src/data/text_settings.dart';
export 'src/data/text_source.dart';
export 'src/data/reading_history.dart';
export 'src/home/resume_cards.dart';
export 'src/plugin/chapters_action.dart'
    show
        ChapterPick,
        ContentsActions,
        chapterPickActions,
        partChaptersProvider,
        partNameProvider;
export 'src/providers/from_start_offer.dart';
export 'src/providers/recent_providers.dart';
export 'src/providers/text_next_lecture_resolver.dart';
export 'src/providers/text_playback.dart';
export 'src/providers/text_providers.dart';
export 'src/router/book_route.dart' show bookRoute;
export 'src/router/text_router.dart';
export 'src/router/text_routes.dart';
export 'src/router/text_tabs.dart';
export 'src/reader/reader_colors.dart' show ReaderColors;
export 'src/reader/shiur.dart' show Shiur;
export 'src/text/fonts.dart' show textShellTextTheme, useBundledFontsOnly;
export 'src/text/text_shell_theme.dart';
export 'src/widgets/from_start_bar.dart' show FromStartBar;

/// The overrides an app on this shell passes to its `ProviderScope`, next to
/// app_core's two infrastructure overrides: the book, where preferences
/// persist, the title, something to tell the reader over the home
/// ([homeNotice]), autoplay's within-the-chapter rule, the app's
/// [layout] of the text and its [plugins] (in order), with their own
/// overrides. Also lists the shell's fonts' licenses on the app's licenses
/// page.
List<Override> textShellOverrides({
  required TextSource source,
  TextSettingsStore? settings,
  required String Function(AppLocalizations words) title,
  Widget? homeNotice,
  TextLayout layout = const PlainTextLayout(),
  List<ReaderPlugin> plugins = const [],
}) => [
  ...textReaderOverrides(
    source: source,
    settings: settings,
    layout: layout,
    plugins: plugins,
  ),
  textShellTitleProvider.overrideWith(
    (ref) => title(ref.watch(interfaceWordsProvider)),
  ),
  homeNoticeProvider.overrideWithValue(homeNotice),
  nextLectureResolverProvider.overrideWith(TextNextLectureResolver.new),
];

/// Names the chapters in the interface's language.
typedef ChapterNames = ChapterName Function(AppLocalizations words);

/// The reader's part of [textShellOverrides], for an app on another shell
/// that mounts [bookRoute]. Autoplay stays that shell's:
/// [TextNextLectureResolver] would stop it after every class the text
/// doesn't follow. [chapterName] and [chapterMark] name the chapters
/// ([chapterNameProvider], [chapterMarkProvider]), and [seriesWording] says
/// what tells the classes' series apart ([seriesWordingProvider]).
List<Override> textReaderOverrides({
  required TextSource source,
  TextSettingsStore? settings,
  ChapterNames? chapterName,
  ChapterName? chapterMark,
  SeriesWording Function(AppLocalizations words)? seriesWording,
  TextLayout layout = const PlainTextLayout(),
  List<ReaderPlugin> plugins = const [],
}) {
  registerFontLicenses();
  assert(_checkExtensions([layout, ...plugins]));
  return [
    textSourceProvider.overrideWithValue(source),
    if (settings != null) textSettingsStoreProvider.overrideWithValue(settings),
    if (chapterName != null)
      chapterNameProvider.overrideWith(
        (ref) => chapterName(ref.watch(interfaceWordsProvider)),
      ),
    if (chapterMark != null) chapterMarkProvider.overrideWithValue(chapterMark),
    if (seriesWording != null)
      seriesWordingProvider.overrideWith(
        (ref) => seriesWording(ref.watch(interfaceWordsProvider)),
      ),
    textLayoutProvider.overrideWithValue(layout),
    readerPluginsProvider.overrideWithValue(List.unmodifiable(plugins)),
    readingSettingsProvider.overrideWithValue([
      ...layout.settings,
      for (final p in plugins) ...p.settings,
    ]),
    ...layout.overrides,
    for (final p in plugins) ...p.overrides,
  ];
}

/// Extensions' ids are unique, and so are their preferences' keys, none of
/// them a core setting's.
bool _checkExtensions(List<TextShellExtension> extensions) {
  final ids = <String>{};
  final keys = <String, String>{};
  for (final e in extensions) {
    if (!ids.add(e.id)) {
      throw AssertionError('Two text shell extensions have the id "${e.id}"');
    }
    for (final TextPref(:key) in e.prefs) {
      if (coreTextSettingsKeys.contains(key)) {
        throw AssertionError(
          '${e.id}\'s preference "$key" is a core text setting\'s key',
        );
      }
      if (keys[key] case final other?) {
        throw AssertionError(
          'The preference "$key" is both $other\'s and ${e.id}\'s',
        );
      }
      keys[key] = e.id;
    }
  }
  return true;
}
