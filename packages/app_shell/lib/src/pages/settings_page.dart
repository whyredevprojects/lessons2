import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import '../class_languages.dart';
import '../library_config.dart';
import '../reading_settings.dart';
import '../router/downloads_route.dart';
import '../widgets/app_menu.dart' show bothLanguages;
import '../widgets/main_scaffold.dart';
import 'auto_download_settings_page.dart';

/// The app's settings, opened from the menu: a full-screen page over the
/// shell. The interface's language, then only what the app offers
/// (its classes' languages, what helps read its text, a second audio version,
/// downloads, and what the app adds).
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, this.homeLocation = '/'});

  /// Where Close goes when there is nothing under the page to go back to.
  final String homeLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notifier = ref.read(appSettingsProvider.notifier);
    final alternate = ref.watch(alternateAudioProvider);
    final autoplay = ref.watch(
      appSettingsProvider.select((s) => s.autoplayNext),
    );
    final reading = [
      for (final row in ref.watch(readingSettingsProvider)) ?row(context, ref),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        leading: context.canPop()
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: l10n.close,
                onPressed: () => context.go(homeLocation),
              ),
      ),
      body: KeyedSubtree(
        key: TestKeys.page(PageId.settings.name),
        child: ListView(
          children: [
            const _LanguageSection(),
            if (ref.watch(libraryConfigProvider).classLanguages != null) ...[
              _SectionHeader(l10n.classLanguages, icon: Icons.filter_list),
              const LanguageFilterChoices(),
            ],
            if (reading.isNotEmpty) ...[
              _SectionHeader(l10n.reading),
              ...reading,
            ],
            _SectionHeader(l10n.listening),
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
              title: Text(l10n.autoplay),
              subtitle: Text(l10n.autoplayDetail),
              value: autoplay,
              onChanged: notifier.setAutoplayNext,
            ),
            if (ref.watch(downloadsSupportedProvider))
              AutoDownloadsEntry(onTap: () => context.push(autoDownloadsPath)),
            ...ref.watch(libraryConfigProvider).settingsItems,
          ],
        ),
      ),
    );
  }
}

/// The interface's language: the device's, or one of the two. Its heading is
/// in both, and each language is named in itself, for whoever can't read the
/// one in use.
class _LanguageSection extends ConsumerWidget {
  const _LanguageSection();

  static const _device = 'system';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = InterfaceLanguage.byCode(
      ref.watch(appSettingsProvider.select((s) => s.language)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          bothLanguages(context, 'App language', 'שפת האפליקציה'),
          icon: Icons.language,
        ),
        RadioGroup<String>(
          groupValue: saved?.code ?? _device,
          onChanged: (code) => ref
              .read(appSettingsProvider.notifier)
              .setLanguage(InterfaceLanguage.byCode(code ?? _device)),
          child: Column(
            children: [
              RadioListTile<String>(
                key: TestKeys.settingsLanguage(_device),
                value: _device,
                title: Text(context.l10n.deviceLanguage),
                subtitle: Text(ref.watch(deviceLanguageProvider).nativeName),
              ),
              for (final language in InterfaceLanguage.values)
                RadioListTile<String>(
                  key: TestKeys.settingsLanguage(language.code),
                  value: language.code,
                  title: Text(language.nativeName),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label, {this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    child: Row(
      spacing: 8,
      children: [
        if (icon case final icon?) Icon(icon, size: 20),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.titleMedium),
        ),
      ],
    ),
  );
}
