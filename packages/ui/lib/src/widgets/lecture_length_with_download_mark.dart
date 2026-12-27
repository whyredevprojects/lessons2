import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/duration_utils.dart';
import 'download_button.dart';

/// A class row's subtitle: the class's own [subtitle], if it has one, over
/// its length, marked with [DownloadStatusGlyph] while it is downloaded or
/// downloading.
///
/// Use [LectureLengthWithDownloadMark.orNull] for a row that should have no
/// subtitle when there is none of these.
class LectureLengthWithDownloadMark extends StatelessWidget {
  const LectureLengthWithDownloadMark({
    super.key,
    this.subtitle,
    required this.durationSeconds,
    this.status,
  });

  /// The row's subtitle, or null when there is nothing to show.
  static Widget? orNull({
    String? subtitle,
    required num durationSeconds,
    DownloadStatus? status,
  }) {
    if (subtitle == null && durationSeconds <= 0 && !_marked(status)) {
      return null;
    }
    return LectureLengthWithDownloadMark(
      subtitle: subtitle,
      durationSeconds: durationSeconds,
      status: status,
    );
  }

  final String? subtitle;
  final num durationSeconds;
  final DownloadStatus? status;

  static bool _marked(DownloadStatus? status) =>
      status == DownloadStatus.downloaded ||
      status == DownloadStatus.downloading;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    if (subtitle == null) return _length(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        if (durationSeconds > 0 || _marked(status)) _length(context),
      ],
    );
  }

  Widget _length(BuildContext context) {
    final length = durationSeconds > 0
        ? formatLength(context.l10n, durationSeconds)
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
