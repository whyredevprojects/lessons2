import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:l10n/l10n.dart';

enum DownloadStatus { notDownloaded, downloading, downloaded }

/// A class's download control: download, cancel while downloading, and a
/// "Remove download" menu once downloaded (a downloaded file is never
/// removed on a single tap).
class DownloadButton extends StatelessWidget {
  const DownloadButton({
    super.key,
    required this.status,
    this.progress = 0.0,
    this.onDownload,
    this.onCancel,
    this.onDelete,
    this.title,
    this.size = 48.0,
  });

  final DownloadStatus status;
  final double progress;
  final VoidCallback? onDownload;
  final VoidCallback? onCancel;
  final VoidCallback? onDelete;

  /// The class's title, for tooltips and screen readers.
  final String? title;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = this.title;
    final percent = (progress * 100).round();
    return SizedBox(
      width: size,
      height: size,
      child: switch (status) {
        DownloadStatus.notDownloaded => IconButton(
          padding: EdgeInsets.zero,
          tooltip: title == null ? l10n.download : l10n.downloadItem(title),
          icon: const Icon(Icons.download_outlined),
          onPressed: onDownload,
        ),
        DownloadStatus.downloading => IconButton(
          padding: EdgeInsets.zero,
          tooltip: title == null
              ? l10n.cancelDownloadPercent(percent)
              : l10n.cancelDownloadItem(title, percent),
          onPressed: onCancel,
          icon: SizedBox.square(
            dimension: 28,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  // Indeterminate until the first bytes arrive (queued).
                  value: progress > 0 ? progress : null,
                  strokeWidth: 2.5,
                ),
                const Icon(Icons.close, size: 14),
              ],
            ),
          ),
        ),
        DownloadStatus.downloaded => MenuAnchor(
          menuChildren: [
            MenuItemButton(
              leadingIcon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
              child: Text(l10n.removeDownload),
            ),
          ],
          builder: (context, controller, _) => IconButton(
            padding: EdgeInsets.zero,
            tooltip: title == null
                ? l10n.downloaded
                : l10n.downloadedItem(title),
            icon: Icon(
              Icons.offline_pin,
              color: Theme.of(context).colorScheme.primary,
            ),
            onPressed: () =>
                controller.isOpen ? controller.close() : controller.open(),
          ),
        ),
      },
    );
  }
}

/// A small, non-interactive mark of a class's download state, for list rows
/// (null when not downloaded).
class DownloadStatusGlyph extends StatelessWidget {
  const DownloadStatusGlyph({super.key, required this.status, this.size = 14});

  final DownloadStatus? status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return switch (status) {
      DownloadStatus.downloaded => Tooltip(
        message: context.l10n.downloaded,
        child: Icon(Icons.offline_pin, size: size, color: color),
      ),
      DownloadStatus.downloading => Tooltip(
        message: context.l10n.downloading,
        child: Icon(Icons.downloading, size: size, color: color),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

@Preview(name: 'DownloadButton - states')
Widget previewDownloadButtons() => const Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    DownloadButton(status: DownloadStatus.notDownloaded),
    DownloadButton(status: DownloadStatus.downloading, progress: 0.4),
    DownloadButton(status: DownloadStatus.downloaded),
  ],
);
