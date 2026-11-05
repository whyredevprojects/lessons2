import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';

import '../test_keys.dart';
import '../utils/duration_utils.dart';

/// Download a group of classes at once (a section's own classes, a series,
/// a teacher's classes on a chapter), showing how many are downloaded.
///
/// One action at a time: Download (all, the rest, or the next [cap]) →
/// Cancel while any are downloading → a Remove menu once all are
/// downloaded. Callers confirm large downloads and removal.
class BulkDownloadBar extends StatelessWidget {
  const BulkDownloadBar({
    super.key,
    required this.title,
    required this.total,
    required this.downloaded,
    required this.downloading,
    this.remainingSeconds = 0,
    this.caveat,
    this.cap,
    this.onDownload,
    this.onCancel,
    this.onRemove,
  });

  /// What the group is, e.g. "12 classes listed here".
  final String title;
  final int total;
  final int downloaded;
  final int downloading;

  /// Length of the classes not downloaded yet.
  final int remainingSeconds;

  /// What the group leaves out, e.g. "Sub-sections aren't included."
  final String? caveat;

  /// The most one Download queues (the label says "next N" above it).
  final int? cap;
  final VoidCallback? onDownload;
  final VoidCallback? onCancel;
  final VoidCallback? onRemove;

  int get _remaining => total - downloaded - downloading;

  String get _downloadLabel {
    final remaining = _remaining;
    if (cap != null && remaining > cap!) return 'Download next $cap';
    if (downloaded + downloading == 0) {
      return total == 1 ? 'Download' : 'Download all';
    }
    return 'Download $remaining more';
  }

  String get _status {
    if (downloading > 0) {
      return 'Downloading… $downloaded of $total downloaded';
    }
    if (downloaded == total) {
      return total == 1 ? 'Downloaded' : 'All $total downloaded';
    }
    if (downloaded == 0) {
      return remainingSeconds <= 0
          ? ''
          : 'About ${formatLength(remainingSeconds)}';
    }
    return '$downloaded of $total downloaded';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allDone = total > 0 && downloaded == total;
    final status = _status;
    final Widget action;
    if (downloading > 0) {
      action = TextButton(onPressed: onCancel, child: const Text('Cancel'));
    } else if (allDone) {
      action = MenuAnchor(
        menuChildren: [
          MenuItemButton(
            leadingIcon: const Icon(Icons.delete_outline),
            onPressed: onRemove,
            child: Text(total == 1 ? 'Remove download' : 'Remove all $total'),
          ),
        ],
        builder: (context, controller, _) => IconButton(
          tooltip: 'Downloaded',
          icon: Icon(Icons.offline_pin, color: theme.colorScheme.primary),
          onPressed: () =>
              controller.isOpen ? controller.close() : controller.open(),
        ),
      );
    } else {
      action = FilledButton.tonalIcon(
        onPressed: onDownload,
        icon: const Icon(Icons.download_outlined, size: 18),
        label: Text(_downloadLabel),
      );
    }

    return Semantics(
      container: true,
      liveRegion: downloading > 0,
      child: Padding(
        key: TestKeys.bulkDownloadBar,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: theme.textTheme.titleSmall),
                      if (status.isNotEmpty)
                        Text(
                          status,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      if (caveat != null)
                        Text(
                          caveat!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                action,
              ],
            ),
            if (downloading > 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: LinearProgressIndicator(
                  value: total == 0 ? null : downloaded / total,
                  minHeight: 3,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'BulkDownloadBar - states')
Widget previewBulkDownloadBar() => const Padding(
  padding: EdgeInsets.all(16),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      BulkDownloadBar(
        title: '12 classes listed here',
        total: 12,
        downloaded: 0,
        downloading: 0,
        remainingSeconds: 34800,
        caveat: "Classes in sub-sections and series aren't included.",
      ),
      BulkDownloadBar(
        title: '12 classes listed here',
        total: 12,
        downloaded: 4,
        downloading: 0,
      ),
      BulkDownloadBar(
        title: '12 classes listed here',
        total: 12,
        downloaded: 4,
        downloading: 3,
      ),
      BulkDownloadBar(
        title: '12 classes listed here',
        total: 12,
        downloaded: 12,
        downloading: 0,
      ),
    ],
  ),
);
