import 'package:data_models/data_models.dart';

/// Where a skip of [delta] from [from] lands: clamped to zero and to
/// [total], where a non-positive [total] (length unknown) sets no end.
Duration skipTarget(Duration from, Duration delta, Duration total) {
  final target = from + delta;
  if (target < Duration.zero) return Duration.zero;
  if (total > Duration.zero && target > total) return total;
  return target;
}

/// The length to show for a class that is not loaded: the [saved] length
/// when there is one, else the catalog's.
Duration savedDisplayDuration(PlaybackPositionItem? saved, Lecture lecture) {
  final savedDuration = saved?.duration ?? Duration.zero;
  return savedDuration > Duration.zero
      ? savedDuration
      : Duration(seconds: lecture.durationSeconds.round());
}
