import 'package:flutter/material.dart';

enum DownloadStatus { notDownloaded, downloading, downloaded, error }

class DownloadButton extends StatelessWidget {
  const DownloadButton({
    super.key,
    required this.status,
    this.progress = 0.0,
    this.onDownload,
    this.onCancel,
    this.onDelete,
    this.size = 36.0,
  });

  final DownloadStatus status;
  final double progress;
  final VoidCallback? onDownload;
  final VoidCallback? onCancel;
  final VoidCallback? onDelete;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: switch (status) {
        DownloadStatus.notDownloaded => IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.download_outlined),
            onPressed: onDownload,
          ),
        DownloadStatus.downloading => GestureDetector(
            onTap: onCancel,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(value: progress, strokeWidth: 2.5),
                Icon(Icons.close, size: size * 0.4),
              ],
            ),
          ),
        DownloadStatus.downloaded => IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.download_done),
            onPressed: onDelete,
          ),
        DownloadStatus.error => IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.error_outline),
            onPressed: onDownload,
          ),
      },
    );
  }
}
