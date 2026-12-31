import 'package:account/account.dart';
import 'package:app_shell/app_shell.dart';
import 'package:app_shell/lecture_page_plugin.dart';
import 'package:class_search/class_search.dart';
import 'package:emunas_data/emunas_data.dart' show EmunasCatalog;
import 'package:goals/goals.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart' show FromStartBar, bookRoute;

import 'emunas_links.dart';
import 'tanya_text.dart' show tanyaCredit;

/// What the app sets about the lecture library, with the [plugins] that add
/// to a class's page.
LibraryConfig emunasLibrary(
  EmunasCatalog catalog, {
  List<LecturePagePlugin> plugins = const [],
}) => LibraryConfig(
  classLanguages: ClassLanguages({
    for (final area in catalog.areas) area.id: area.classes.length,
  }),
  appBarActions: const [LanguageFilterButton()],
  title: 'Emunas',
  homeHeader: (_) => const MashgiachHeader(),
  onAbout: showEmunasAbout,
  lecturePagePlugins: plugins,
  underMiniPlayer: (_) => const FromStartBar(),
  itemsActions: const [SetGoalAction()],
  tabs: [
    classSearchTab(),
    LibraryTab(
      name: 'tanya',
      label: tanyaName,
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
      route: bookRoute(),
    ),
    goalsTab(),
  ],
  menuItems: const [AccountMenuItem()],
  settingsItems: const [AccountSettingsItem()],
  fullPages: accountPages(),
  classLinks: EmunasLinks(catalog),
);

String tanyaName(AppLocalizations words) => words.pick(en: 'Tanya', he: 'תניא');

const _hebrewName = 'הגה"צ רבי משה וולפסון זצ"ל';

String mashgiachName(AppLocalizations words) =>
    words.pick(en: 'Harav Moshe Wolfson zt"l', he: _hebrewName);

/// The top of the home page: a small picture beside the Mashgiach's name.
class MashgiachHeader extends StatelessWidget {
  const MashgiachHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      spacing: 16,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            'assets/images/mashgiach.jpg',
            width: 64,
            height: 64,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                mashgiachName(context.l10n),
                style: theme.textTheme.titleLarge,
              ),
              if (!context.l10n.isHebrew)
                Text(
                  _hebrewName,
                  textDirection: TextDirection.rtl,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The page's section on the app is in the emunas repository.
final privacyPolicy = Uri.parse('https://emunas.com/privacy/');

class EmunasIcon extends StatelessWidget {
  const EmunasIcon({super.key, required this.size});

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

void showEmunasAbout(BuildContext context) {
  final theme = Theme.of(context);
  final words = context.l10n;
  showAboutDialog(
    context: context,
    applicationName: 'Emunas',
    applicationIcon: const EmunasIcon(size: 48),
    children: [
      Text(
        words.pick(
          en: 'The shiurim of Harav Moshe Wolfson zt"l.',
          he: 'שיעורי $_hebrewName.',
        ),
      ),
      const SizedBox(height: 12),
      Text(
        words.pick(
          en:
              'The notes and chapters of each class were prepared by AI from '
              'the recording and not reviewed. The recording is the source.',
          he:
              'הסיכומים וחלוקת השיעורים לחלקים הוכנו בידי AI מתוך ההקלטה, ולא '
              'נבדקו. המקור הוא ההקלטה.',
        ),
      ),
      const SizedBox(height: 12),
      Text(
        words.pick(
          en: 'The text of the Tanya: $tanyaCredit.',
          he: 'נוסח התניא: ${ltr('$tanyaCredit.')}',
        ),
      ),
      const SizedBox(height: 12),
      PrivacyPolicyButton(privacyPolicy),
      const SizedBox(height: 12),
      Text(
        'לעילוי נשמת אשר בן ישראל',
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}
