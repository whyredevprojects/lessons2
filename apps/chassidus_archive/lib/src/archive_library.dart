import 'package:app_shell/app_shell.dart';
import 'package:app_shell/lecture_page_plugin.dart';
import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_library/text_library.dart';
import 'package:text_shell/text_shell.dart' show FromStartBar;

import 'language_filter.dart';
import 'sefarim.dart';

const appName = 'Chassidus Archive';

/// The page is the archive site's, in the chassidus-archive repository.
final privacyPolicy = Uri.parse(
  'https://archive.shiurim.torahlearningtools.com/about/privacy',
);

/// What the app sets about the lecture library, with the [plugins] that add
/// to a class's page.
LibraryConfig archiveLibrary(
  ArchiveCatalog catalog,
  List<ArchiveBook> books, {
  List<LecturePagePlugin> plugins = const [],
}) => LibraryConfig(
  title: appName,
  showMenu: true,
  onAbout: (context) => showArchiveAbout(context, catalog, books),
  lecturePagePlugins: plugins,
  underMiniPlayer: (_) => const FromStartBar(),
  appBarActions: [LanguageFilterButton(catalog: catalog)],
  tabs: [
    LibraryTab(
      name: 'text',
      label: 'Library',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
      route: libraryRoute(),
    ),
  ],
);

void showArchiveAbout(
  BuildContext context,
  ArchiveCatalog catalog,
  List<ArchiveBook> books,
) {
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
  showAboutDialog(
    context: context,
    applicationName: appName,
    applicationIcon: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset('assets/icon/icon.png', width: 48, height: 48),
    ),
    children: [
      Text(
        '${classCount(catalog.recordings.length)} on Chassidus and the Rambam. '
        'Everything but the audio is in the app.',
      ),
      section(
        'The classes',
        'From ${[for (final s in catalog.sources) s.name.text].join(', ')}. '
            'Each class links to its page there.',
      ),
      section(
        'The notes',
        'Written by AI from computer transcripts of the recordings, and not '
            'reviewed. The recording is the source.',
      ),
      section(
        'The seforim',
        'The text is from Sefaria. ${[for (final b in books) '${b.name.text}: ${creditOf(b)}.'].join(' ')} '
            'The lines were matched to the classes by computer.',
      ),
      const SizedBox(height: 12),
      PrivacyPolicyButton(privacyPolicy),
    ],
  );
}
