import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
        title: const Text('Downloads'),
        leading:
            context.canPop()
                ? null
                : IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Close',
                  onPressed:
                      () =>
                          context.canPop()
                              ? context.pop()
                              : context.go(homeLocation),
                ),
      ),
      body: KeyedSubtree(
        key: TestKeys.page(PageId.downloads.name),
        child: ListView(
          children: [
            AutoDownloadsEntry(onTap: () => context.push(autoDownloadsPath)),
            const Divider(height: 1),
            ...downloadsAsync.when(
              loading:
                  () => const [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
              error:
                  (e, _) => [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Error: $e'),
                    ),
                  ],
              data: (downloads) => _lists(context, ref, service, downloads),
            ),
            if (service.supportsCustomLocation) ...[
              const Divider(height: 32),
              _sectionHeader(context, 'Download location'),
              ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: Text(
                  locationUri == null
                      ? 'App storage (default)'
                      : (locationName ?? 'Picked folder'),
                ),
                subtitle: Text(
                  locationUri == null
                      ? 'Pick a folder to see downloads in your files app. '
                          'Changes apply to future downloads only.'
                      : 'Changes apply to future downloads only.',
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Row(
                  children: [
                    FilledButton(
                      onPressed: service.pickLocation,
                      child: const Text('Change'),
                    ),
                    if (locationUri != null) ...[
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: service.clearLocation,
                        child: const Text('Use app storage'),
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
    final completed =
        downloads.where((d) => d.isFinished).toList()
          ..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
    return [
      if (active.isNotEmpty) ...[
        _sectionHeader(
          context,
          'Downloading (${active.length})',
          action: TextButton(
            onPressed:
                () => cancelDownloads(service, [
                  for (final d in active) d.lectureId,
                ], ref.read(downloadIndexProvider)),
            child: const Text('Cancel all'),
          ),
        ),
        for (final d in active)
          ListTile(
            title: Text(d.title),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: LinearProgressIndicator(
                value: (d.progress ?? 0) > 0 ? d.progress : null,
              ),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Cancel download',
              onPressed: () => service.cancel(d.lectureId),
            ),
          ),
        const Divider(height: 32),
      ],
      _sectionHeader(context, 'Downloaded'),
      if (completed.isEmpty)
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text('No downloads yet.'),
        )
      else ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            completed.length == 1 ? '1 class' : '${completed.length} classes',
          ),
        ),
        for (final d in completed)
          ListTile(
            leading: const Icon(Icons.offline_pin_outlined),
            title: Text(d.title),
            subtitle: _FileSize(d.lectureId),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Remove download',
              onPressed: () => service.delete(d.lectureId),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.delete_sweep_outlined),
              label: const Text('Delete all'),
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
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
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
    return Text(bytes == null ? '' : _formatMegabytes(bytes));
  }
}

/// [bytes] in megabytes to one decimal place ("12.3 MB").
String _formatMegabytes(int bytes) =>
    '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
