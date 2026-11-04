import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:offline/offline.dart';
import 'package:ui/ui.dart';

import 'auto_download_settings_page.dart';

import '../router/downloads_route.dart';
import '../widgets/download_actions.dart';
import '../widgets/main_scaffold.dart';

/// Manage downloads: those in progress (cancel), those on the device
/// (remove), and where new ones are saved. A full-screen page over the
/// shell (a root route), opened from the Downloads action on every page.
class DownloadsPage extends ConsumerStatefulWidget {
  const DownloadsPage({super.key});

  @override
  ConsumerState<DownloadsPage> createState() => _DownloadsPageState();
}

class _DownloadsPageState extends ConsumerState<DownloadsPage> {
  @override
  Widget build(BuildContext context) {
    final settingsRepo = ref.watch(downloadSettingsRepositoryProvider);
    final downloadsAsync = ref.watch(visibleDownloadsProvider);
    final service = ref.watch(downloadServiceProvider);
    final locationUri = settingsRepo.getLocationUri();
    final locationName = settingsRepo.getLocationName();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Downloads'),
        leading:
            context.canPop()
                ? null
                : IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Close',
                  onPressed: () => context.go('/'),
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
              data: (downloads) => _lists(context, service, downloads),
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
                      onPressed: () async {
                        if (await service.pickLocation() && mounted) {
                          setState(() {});
                        }
                      },
                      child: const Text('Change'),
                    ),
                    if (locationUri != null) ...[
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: () async {
                          await settingsRepo.clearLocationUri();
                          if (mounted) setState(() {});
                        },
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
            onPressed: () async {
              for (final d in active) {
                await service.cancel(d.lectureId);
              }
            },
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
            subtitle: Text(_formatSize(d.filePath)),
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
                for (final d in completed) {
                  await service.delete(d.lectureId);
                }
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

  String _formatSize(String filePath) {
    if (filePath.isEmpty) return '';
    try {
      final bytes = File(filePath).statSync().size;
      if (bytes < 0) return ''; // not found
      final mb = bytes / (1024 * 1024);
      return '${mb.toStringAsFixed(1)} MB';
    } catch (_) {
      return '';
    }
  }
}
