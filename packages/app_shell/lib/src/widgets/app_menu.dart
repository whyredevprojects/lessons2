import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import '../library_config.dart';
import '../router/library_paths.dart';
import '../router/settings_route.dart';
import 'download_actions.dart';

/// The app's menu ([LibraryConfig.showMenu]), a drawer: the catalog's
/// areas, Downloads, Settings, About. Choosing an area goes to its home.
class AppMenu extends ConsumerWidget {
  const AppMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(libraryConfigProvider);
    final areas =
        ref.watch(homeDataProvider).value?.areas ?? const <ContentArea>[];
    final current = ref.watch(currentAreaProvider);
    final onAbout = config.onAbout;

    void close() => Scaffold.of(context).closeDrawer();

    // Back closes the menu: without this the tab under it takes Back first.
    return BackButtonListener(
      onBackButtonPressed: () async {
        close();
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
                  config.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (areas.length > 1) ...[
                for (final area in areas)
                  ListTile(
                    key: TestKeys.menuArea(area.id),
                    title: Text(area.title),
                    selected: area.id == current?.id,
                    trailing: area.id == current?.id
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () {
                      ref.read(appSettingsProvider.notifier).setArea(area.id);
                      close();
                      context.go(LibraryPaths.home);
                    },
                  ),
                const Divider(),
              ],
              if (ref.watch(downloadsSupportedProvider))
                ListTile(
                  key: TestKeys.menuDownloads,
                  leading: const Icon(Icons.download_for_offline_outlined),
                  title: const Text('Downloads'),
                  onTap: () {
                    close();
                    openDownloads(GoRouter.of(context));
                  },
                ),
              ListTile(
                key: TestKeys.menuSettings,
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Settings'),
                onTap: () {
                  close();
                  context.push(settingsPath);
                },
              ),
              if (onAbout != null)
                ListTile(
                  key: TestKeys.menuAbout,
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About'),
                  onTap: () {
                    close();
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
