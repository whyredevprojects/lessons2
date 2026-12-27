import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart';

import '../widgets/download_actions.dart';
import '../widgets/main_scaffold.dart';

/// The automatic-downloads settings, opened from the top of the Downloads
/// page.
class AutoDownloadSettingsPage extends ConsumerWidget {
  const AutoDownloadSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final autoRecords = ref.watch(autoDownloadRecordsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.automaticDownloads)),
      body: KeyedSubtree(
        key: TestKeys.page(PageId.autoDownloads.name),
        child: AutoDownloadSettingsScreen(
          enabled: settings.autoDownload,
          lookAhead: settings.autoDownloadLookAhead,
          maxKept: settings.autoDownloadMaxKept,
          wifiOnly: settings.autoDownloadWifiOnly,
          autoDownloadCount: autoRecords.length,
          lookAheadMax: kAutoDownloadLookAheadMax,
          maxKeptMin: kAutoDownloadMaxKeptMin,
          maxKeptMax: kAutoDownloadMaxKeptMax,
          onEnabledChanged: notifier.setAutoDownload,
          onLookAheadChanged: notifier.setAutoDownloadLookAhead,
          onMaxKeptChanged: notifier.setAutoDownloadMaxKept,
          onWifiOnlyChanged: notifier.setAutoDownloadWifiOnly,
          onRemoveAll: () async {
            if (!await confirmRemoveDownloads(context, autoRecords.length)) {
              return;
            }
            await ref.read(autoDownloadControllerProvider.notifier).removeAll();
          },
        ),
      ),
    );
  }
}

/// The entry row at the top of the Downloads page: what automatic downloads
/// are set to, opening their settings.
class AutoDownloadsEntry extends ConsumerWidget {
  const AutoDownloadsEntry({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appSettingsProvider);
    final ahead = effectiveLookAhead(
      s.autoDownloadLookAhead,
      s.autoDownloadMaxKept,
    );
    return ListTile(
      key: TestKeys.autoDownloadsEntry,
      leading: const Icon(Icons.autorenew),
      title: Text(context.l10n.automaticDownloads),
      subtitle: Text(
        !s.autoDownload
            ? context.l10n.offState
            : [
                context.l10n.onState,
                context.l10n.aheadCount(ahead),
                context.l10n.keepsUpTo(s.autoDownloadMaxKept),
                if (s.autoDownloadWifiOnly) context.l10n.wifiOnly,
              ].join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
