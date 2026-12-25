import 'package:app_shell/app_shell.dart';
import 'package:app_shell/lecture_page_plugin.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart' show FromStartBar, bookRoute;
import 'package:url_launcher/url_launcher.dart';

import 'tanya_text.dart' show tanyaCredit;

/// What the app sets about the lecture library, with the [plugins] that add
/// to a class's page.
LibraryConfig emunasLibrary({List<LecturePagePlugin> plugins = const []}) =>
    LibraryConfig(
      title: 'Emunas',
      showMenu: true,
      homeHeader: (_) => const MashgiachHeader(),
      onAbout: showEmunasAbout,
      lecturePagePlugins: plugins,
      underMiniPlayer: (_) => const FromStartBar(),
      tabs: [
        LibraryTab(
          name: 'tanya',
          label: 'Tanya',
          icon: Icons.menu_book_outlined,
          selectedIcon: Icons.menu_book,
          route: bookRoute(),
        ),
      ],
    );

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
                'Harav Moshe Wolfson zt"l',
                style: theme.textTheme.titleLarge,
              ),
              Text(
                'הגה"צ רבי משה וולפסון זצ"ל',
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

/// Google Play wants the policy linked in the app as well as in the store. The
/// page's section on the app is in the emunas repository.
final privacyPolicy = Uri.parse('https://emunas.com/privacy/');

/// Opens the privacy policy; the address is on the button, for a device with
/// no browser to open it.
class PrivacyPolicyButton extends StatelessWidget {
  const PrivacyPolicyButton({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () async {
      try {
        await launchUrl(privacyPolicy, mode: LaunchMode.externalApplication);
      } on PlatformException {
        // No browser.
      }
    },
    child: const Text('Privacy policy: emunas.com/privacy'),
  );
}

void showEmunasAbout(BuildContext context) {
  final theme = Theme.of(context);
  showAboutDialog(
    context: context,
    applicationName: 'Emunas',
    applicationIcon: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset('assets/icon/icon.png', width: 48, height: 48),
    ),
    children: [
      const Text('The shiurim of Harav Moshe Wolfson zt"l.'),
      const SizedBox(height: 12),
      const Text(
        'The notes and chapters of each class were prepared by AI from the '
        'recording and not reviewed. The recording is the source.',
      ),
      const SizedBox(height: 12),
      const Text('The text of the Tanya: $tanyaCredit.'),
      const SizedBox(height: 12),
      const PrivacyPolicyButton(),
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
