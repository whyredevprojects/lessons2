import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import '../router/downloads_route.dart';
import '../widgets/main_scaffold.dart';
import 'auto_download_settings_page.dart';

/// The app's settings, opened from the menu: a full-screen page over the
/// shell. Shows only what the app offers (areas, a
/// second audio version, downloads).
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, this.homeLocation = '/'});

  /// Where Close goes when there is nothing under the page to go back to.
  final String homeLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(appSettingsProvider.notifier);
    final areas =
        ref.watch(homeDataProvider).value?.areas ?? const <ContentArea>[];
    final area = ref.watch(currentAreaProvider);
    final alternate = ref.watch(alternateAudioProvider);
    final autoplay = ref.watch(
      appSettingsProvider.select((s) => s.autoplayNext),
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: context.canPop()
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Close',
                onPressed: () => context.go(homeLocation),
              ),
      ),
      body: KeyedSubtree(
        key: TestKeys.page(PageId.settings.name),
        child: ListView(
          children: [
            if (areas.length > 1) ...[
              const _SectionHeader('Browse'),
              RadioGroup<String>(
                groupValue: area?.id,
                onChanged: (id) {
                  if (id != null) notifier.setArea(id);
                },
                child: Column(
                  children: [
                    for (final a in areas)
                      RadioListTile<String>(
                        key: TestKeys.settingsArea(a.id),
                        value: a.id,
                        title: Text(a.title),
                      ),
                  ],
                ),
              ),
            ],
            const _SectionHeader('Listening'),
            if (alternate != null)
              SwitchListTile(
                key: TestKeys.settingsAudioVersion,
                title: Text(alternate.title),
                subtitle: Text(alternate.description),
                value: ref.watch(preferredAudioVersionProvider) != null,
                onChanged: (on) =>
                    notifier.setAudioVersion(on ? alternate.id : null),
              ),
            SwitchListTile(
              key: TestKeys.settingsAutoplay,
              title: const Text('Autoplay'),
              subtitle: const Text('Play the next class when one ends'),
              value: autoplay,
              onChanged: notifier.setAutoplayNext,
            ),
            if (ref.watch(downloadsSupportedProvider))
              AutoDownloadsEntry(onTap: () => context.push(autoDownloadsPath)),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    child: Text(label, style: Theme.of(context).textTheme.titleMedium),
  );
}
