import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import '../library_config.dart';
import '../router/settings_route.dart';
import 'download_actions.dart';

/// [en] and [he] on one line, the interface's own first.
String bothLanguages(BuildContext context, String en, String he) =>
    joinIsolated(context.l10n.isHebrew ? [he, en] : [en, he]);

/// The menu of every app, a drawer, under the app's [title]: Downloads,
/// Settings, the app's own ([LibraryConfig.menuItems]), About.
class AppMenu extends ConsumerWidget {
  const AppMenu({super.key, required this.title});

  final String title;

  /// Closes the menu that [context] is in, before what was tapped opens.
  static void close(BuildContext context) => Scaffold.of(context).closeDrawer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(libraryConfigProvider);
    final onAbout = config.onAbout;

    // Back closes the menu: without this the tab under it takes Back first.
    return BackButtonListener(
      onBackButtonPressed: () async {
        close(context);
        return true;
      },
      child: Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (ref.watch(downloadsSupportedProvider))
                ListTile(
                  key: TestKeys.menuDownloads,
                  leading: const Icon(Icons.download_for_offline_outlined),
                  title: Text(context.l10n.downloads),
                  onTap: () {
                    close(context);
                    openDownloads(GoRouter.of(context));
                  },
                ),
              ListTile(
                key: TestKeys.menuSettings,
                leading: const Icon(Icons.settings_outlined),
                title: Text(context.l10n.settings),
                // In both languages, for whoever can't read the one in use.
                subtitle: Text(bothLanguages(context, 'Language', 'שפה')),
                onTap: () {
                  close(context);
                  context.push(settingsPath);
                },
              ),
              ...config.menuItems,
              if (onAbout != null)
                ListTile(
                  key: TestKeys.menuAbout,
                  leading: const Icon(Icons.info_outline),
                  title: Text(context.l10n.about),
                  onTap: () {
                    close(context);
                    // The drawer's own context goes away as it closes.
                    onAbout(Navigator.of(context, rootNavigator: true).context);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
