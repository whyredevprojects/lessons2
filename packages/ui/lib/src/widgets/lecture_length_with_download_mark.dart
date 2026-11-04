import 'package:flutter/material.dart';

import '../utils/duration_utils.dart';
import 'download_button.dart';

/// A class row's subtitle: its length, marked with [DownloadStatusGlyph]
/// while it is downloaded or downloading.
///
/// Use [LectureLengthWithDownloadMark.orNull] for a row that should have no
/// subtitle when there is neither a length nor a mark.
class LectureLengthWithDownloadMark extends StatelessWidget {
  const LectureLengthWithDownloadMark({
    super.key,
    required this.durationSeconds,
    this.status,
  });

  /// The subtitle, or null when the length is unknown and nothing is marked.
  static Widget? orNull({
    required num durationSeconds,
    DownloadStatus? status,
  }) {
    if (durationSeconds <= 0 && !_marked(status)) return null;
    return LectureLengthWithDownloadMark(
      durationSeconds: durationSeconds,
      status: status,
    );
  }

  final num durationSeconds;
  final DownloadStatus? status;

  static bool _marked(DownloadStatus? status) =>
      status == DownloadStatus.downloaded ||
      status == DownloadStatus.downloading;

  @override
  Widget build(BuildContext context) {
    final length = durationSeconds > 0
        ? formatDuration(durationSeconds.toDouble())
        : null;
    // The glyph draws nothing for other states, but the Row would still
    // change the layout, so unmarked rows stay a plain Text.
    if (!_marked(status)) return Text(length ?? '');
    return Row(
      children: [
        DownloadStatusGlyph(status: status),
        if (length != null) ...[const SizedBox(width: 4), Text(length)],
      ],
    );
  }
}
