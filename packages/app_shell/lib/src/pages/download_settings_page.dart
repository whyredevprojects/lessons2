import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/offline_providers.dart';
import '../widgets/main_scaffold.dart';

class DownloadSettingsPage extends ConsumerWidget {
  const DownloadSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsRepo = ref.watch(downloadSettingsRepositoryProvider);
    final downloadsAsync = ref.watch(allDownloadsProvider);
    final service = ref.watch(downloadServiceProvider);
    final locationUri = settingsRepo.getLocationUri();

    return PageScaffold(
      pageId: PageId.downloads,
      appBarActions: [
        IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Close',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ],
      body: ListView(
        children: [
          _sectionHeader(context, 'Download location'),
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: Text(_displayLocation(locationUri)),
            subtitle: const Text('Changes apply to future downloads only'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                FilledButton(
                  onPressed: () async {
                    final uri = await FileDownloader().uri.pickDirectory();
                    if (uri != null) {
                      await settingsRepo.setLocationUri(uri.toString());
                      if (context.mounted) {
                        (context as Element).markNeedsBuild();
                      }
                    }
                  },
                  child: const Text('Change'),
                ),
                if (locationUri != null) ...[
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: () async {
                      await settingsRepo.clearLocationUri();
                      if (context.mounted) {
                        (context as Element).markNeedsBuild();
                      }
                    },
                    child: const Text('Remove'),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 32),
          _sectionHeader(context, 'Downloaded content'),
          downloadsAsync.when(
            loading:
                () => const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
            error:
                (e, _) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Error: $e'),
                ),
            data: (downloads) {
              final completed =
                  downloads.where((d) => d.taskId == null).toList();
              if (completed.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No downloads yet.'),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text('${completed.length} downloaded'),
                  ),
                  ...completed.map(
                    (d) => ListTile(
                      title: Text(d.title),
                      subtitle: Text(_formatSize(d.filePath)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => service.delete(d.lectureId),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.delete_sweep_outlined),
                      label: const Text('Delete all'),
                      onPressed: () async {
                        for (final d in completed) {
                          await service.delete(d.lectureId);
                        }
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(label, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  String _displayLocation(String? uri) {
    if (uri == null) return 'App storage (default)';
    final decoded = Uri.tryParse(uri);
    final segments = decoded?.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments == null || segments.isEmpty) return uri;
    return '…/${segments.last}';
  }

  String _formatSize(String filePath) {
    if (filePath.isEmpty) return '';
    try {
      final bytes = File(filePath).statSync().size;
      final mb = bytes / (1024 * 1024);
      return '${mb.toStringAsFixed(1)} MB';
    } catch (_) {
      return '';
    }
  }
}
