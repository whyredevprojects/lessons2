import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart';

import 'auto_download_settings_page.dart';

import '../router/downloads_route.dart';
import '../widgets/download_actions.dart';
import '../widgets/main_scaffold.dart';

/// Manage downloads: those in progress (cancel), those on the device
/// (remove), and where new ones are saved. A full-screen page over the
/// shell (a root route), opened from the Downloads action on every page.
class DownloadsPage extends ConsumerWidget {
  const DownloadsPage({super.key, this.homeLocation = '/'});

  /// Where Close goes when there is nothing under the page to go back to.
  final String homeLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadsAsync = ref.watch(visibleDownloadsProvider);
    final service = ref.watch(downloadServiceProvider);
    final location =
        ref.watch(downloadLocationProvider).value ?? (uri: null, name: null);
    final locationUri = location.uri;
    final locationName = location.name;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.downloads),
        leading: context.canPop()
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: context.l10n.close,
                onPressed: () => context.go(homeLocation),
              ),
      ),
      body: KeyedSubtree(
        key: TestKeys.page(PageId.downloads.name),
        child: ListView(
          children: [
            AutoDownloadsEntry(onTap: () => context.push(autoDownloadsPath)),
            const Divider(height: 1),
            ...downloadsAsync.when(
              loading: () => const [
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (e, _) => [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(context.l10n.error('$e')),
                ),
              ],
              data: (downloads) => _lists(context, ref, service, downloads),
            ),
            if (service.supportsCustomLocation) ...[
              const Divider(height: 32),
              _sectionHeader(context, context.l10n.downloadLocation),
              ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: Text(
                  locationUri == null
                      ? context.l10n.appStorage
                      : (locationName ?? context.l10n.pickedFolder),
                ),
                subtitle: Text(
                  locationUri == null
                      ? context.l10n.pickFolderDetail
                      : context.l10n.futureDownloadsOnly,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Row(
                  children: [
                    FilledButton(
                      onPressed: service.pickLocation,
                      child: Text(context.l10n.change),
                    ),
                    if (locationUri != null) ...[
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: service.clearLocation,
                        child: Text(context.l10n.useAppStorage),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _lists(
    BuildContext context,
    WidgetRef ref,
    DownloadService service,
    List<DownloadedLecture> downloads,
  ) {
    final active = downloads.where((d) => d.isInProgress).toList();
    final completed = downloads.where((d) => d.isFinished).toList()
      ..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
    return [
      if (active.isNotEmpty) ...[
        _sectionHeader(
          context,
          context.l10n.downloadingCount(active.length),
          action: TextButton(
            onPressed: () => cancelDownloads(service, [
              for (final d in active) d.lectureId,
            ], ref.read(downloadIndexProvider)),
            child: Text(context.l10n.cancelAll),
          ),
        ),
        for (final d in active)
          ListRow(
            last: d == active.last,
            child: ListTile(
              title: Text(d.title),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: LinearProgressIndicator(
                  value: (d.progress ?? 0) > 0 ? d.progress : null,
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                tooltip: context.l10n.cancelDownload,
                onPressed: () => service.cancel(d.lectureId),
              ),
            ),
          ),
        const Divider(height: 32),
      ],
      _sectionHeader(context, context.l10n.downloaded),
      if (completed.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(context.l10n.noDownloads),
        )
      else ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(context.l10n.classCount(completed.length)),
        ),
        for (final d in completed)
          ListRow(
            last: d == completed.last,
            child: ListTile(
              leading: const Icon(Icons.offline_pin_outlined),
              title: Text(d.title),
              subtitle: _FileSize(d.lectureId),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: context.l10n.removeDownload,
                onPressed: () => service.delete(d.lectureId),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.delete_sweep_outlined),
              label: Text(context.l10n.deleteAll),
              onPressed: () async {
                if (!await confirmRemoveDownloads(context, completed.length)) {
                  return;
                }
                await removeDownloads(service, [
                  for (final d in completed) d.lectureId,
                ], ref.read(downloadIndexProvider));
              },
            ),
          ),
        ),
      ],
    ];
  }

  Widget _sectionHeader(BuildContext context, String label, {Widget? action}) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.titleMedium),
          ),
          if (action != null) action,
        ],
      ),
    );
  }
}

/// A finished download's size, as "12.3 MB"; empty when it can't be read.
class _FileSize extends ConsumerWidget {
  const _FileSize(this.lectureId);

  final String lectureId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref.watch(downloadFileSizeProvider(lectureId)).value;
    return Text(bytes == null ? '' : _formatMegabytes(context.l10n, bytes));
  }
}

/// [bytes] in megabytes to one decimal place ("12.3 MB").
String _formatMegabytes(AppLocalizations l10n, int bytes) =>
    l10n.megabytes((bytes / (1024 * 1024)).toStringAsFixed(1));
