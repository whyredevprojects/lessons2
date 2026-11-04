import 'package:data_models/data_models.dart';

/// Where a class resumes from its [saved] position: null (start from the
/// beginning) when nothing was saved, it was saved at zero, or it is within
/// [slack] of the end of a known duration (a class heard to its tail starts
/// over rather than ending at once).
Duration? resumePoint(
  PlaybackPositionItem? saved, {
  Duration slack = const Duration(seconds: 2),
}) {
  if (saved == null || saved.position <= Duration.zero) return null;
  final nearEnd =
      saved.duration > Duration.zero && saved.duration - saved.position < slack;
  return nearEnd ? null : saved.position;
}
