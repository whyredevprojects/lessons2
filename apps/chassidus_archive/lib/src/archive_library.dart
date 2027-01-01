import 'package:ai_goals/ai_goals.dart';
import 'package:account/account.dart';
import 'package:app_shell/app_shell.dart';
import 'package:app_shell/lecture_page_plugin.dart';
import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:class_search/class_search.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:goals/goals.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlists/playlists.dart';
import 'package:text_library/text_library.dart';
import 'package:text_shell/text_shell.dart' show FromStartBar;

import 'archive_content.dart' show NameIn;
import 'archive_links.dart';
import 'sefarim.dart';

const appName = 'Chassidus Archive';

/// The page is the archive site's, in the chassidus-archive repository.
final privacyPolicy = Uri.parse(
  'https://archive.shiurim.torahlearningtools.com/about/privacy',
);

/// Where to write about the app, as on the site.
const contactAddress = 'admin@torahlearningtools.com';

/// What the app sets about the lecture library, with the [plugins] that add
/// to a class's page.
LibraryConfig archiveLibrary(
  ArchiveCatalog catalog,
  List<ArchiveBook> books, {
  List<LecturePagePlugin> plugins = const [],
}) => LibraryConfig(
  title: appName,
  onAbout: (context) => showArchiveAbout(context, catalog, books),
  contact: contactAddress,
  lecturePagePlugins: plugins,
  classLanguages: ClassLanguages({
    for (final l in SpokenLanguage.values) l.code: _count(catalog, l),
  }, withNone: _count(catalog, null)),
  underMiniPlayer: (_) => const Column(
    mainAxisSize: MainAxisSize.min,
    children: [FromStartBar(), BackToPlaylistBar()],
  ),
  appBarActions: const [LanguageFilterButton()],
  slimNavigation: true,
  classLinks: const ArchiveLinks(),
  itemsActions: const [SetGoalAction(), AddToPlaylistAction()],
  tabs: [
    classSearchTab(),
    playlistsTab(),
    LibraryTab(
      name: 'text',
      label: (words) => words.library,
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
      route: libraryRoute(),
    ),
    goalsTab(routes: aiGoalRoutes()),
  ],
  menuItems: const [AccountMenuItem()],
  settingsItems: const [AccountSettingsItem()],
  fullPages: accountPages(),
);

int _count(ArchiveCatalog catalog, SpokenLanguage? language) =>
    catalog.recordings.where((r) => r.language == language).length;

class ArchiveIcon extends StatelessWidget {
  const ArchiveIcon({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size / 4),
    child: Image.asset(
      'assets/icon/icon.png',
      width: size,
      height: size,
      excludeFromSemantics: true,
    ),
  );
}

void showArchiveAbout(
  BuildContext context,
  ArchiveCatalog catalog,
  List<ArchiveBook> books,
) {
  final words = context.l10n;
  final title = Theme.of(context).textTheme.titleSmall;
  Widget section(String name, String text) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(name, style: title),
        Text(text),
      ],
    ),
  );
  final sources = [for (final s in catalog.sources) isolated(s.name.of(words))]
      .join(', ');
  // The credits are in the words their licenses give.
  final credits = [
    for (final b in books)
      '${isolated(b.name.of(words))}: ${ltr('${creditOf(b)}.')}',
  ].join(' ');
  showAboutDialog(
    context: context,
    applicationName: appName,
    applicationIcon: const ArchiveIcon(size: 48),
    children: [
      Text(
        words.pick(
          en:
              '${words.classCount(catalog.recordings.length)} on Chassidus and '
              'the Rambam.${kIsWeb ? '' : ' Everything but the audio, and the '
                        'search inside the classes, is kept on the device.'}',
          he:
              '${words.classCount(catalog.recordings.length)} בחסידות '
              'וברמב״ם.${kIsWeb ? '' : ' הכול נשמר במכשיר, מלבד השמע והחיפוש '
                        'בתוך השיעורים.'}',
        ),
      ),
      // Over the long credits, where it is seen.
      section(words.feedbackTitle, words.feedbackDetail),
      EmailButton(
        address: contactAddress,
        subject: '$appName app: feedback',
        label: words.feedbackWrite,
      ),
      section(
        words.classes,
        words.pick(
          en: 'From $sources. Most classes link to their page there.',
          he: 'מתוך $sources. ברוב השיעורים יש קישור לדף שלהם שם.',
        ),
      ),
      section(
        words.pick(en: 'The notes', he: 'הסיכומים'),
        words.pick(
          en:
              'Written by AI from computer transcripts of the recordings, and '
              'not reviewed. The recording is the source.',
          he:
              'נכתבו בידי AI מתוך תמלולי מחשב של ההקלטות, ולא נבדקו. המקור '
              'הוא ההקלטה.',
        ),
      ),
      section(
        words.pick(en: 'The seforim', he: 'הספרים'),
        words.pick(
          en:
              'The text is from Sefaria. $credits The lines were matched to '
              'the classes by computer.',
          he:
              'הטקסט מאתר ספריא. $credits התאמת השורות לשיעורים נעשתה בידי '
              'מחשב.',
        ),
      ),
      const SizedBox(height: 12),
      PrivacyPolicyButton(privacyPolicy),
    ],
  );
}
