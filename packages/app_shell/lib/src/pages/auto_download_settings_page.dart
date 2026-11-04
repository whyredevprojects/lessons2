import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
      appBar: AppBar(title: const Text('Automatic downloads')),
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
            final ids = [for (final r in autoRecords) r.lectureId];
            if (!await confirmRemoveDownloads(context, ids.length)) return;
            final service = ref.read(downloadServiceProvider);
            for (final id in ids) {
              await service.removeAuto(id);
            }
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
      title: const Text('Automatic downloads'),
      subtitle: Text(
        !s.autoDownload
            ? 'Off'
            : [
              'On',
              '$ahead ahead',
              'keeps up to ${s.autoDownloadMaxKept}',
              if (s.autoDownloadWifiOnly) 'Wi-Fi only',
            ].join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
