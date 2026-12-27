import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/playback_providers.dart';

/// A list of classes the listener chose to go through (a goal, say). While
/// it [holds] the class that plays, what comes next is the list's, before
/// the shell's own rule ([nextLectureResolverProvider]).
abstract interface class LectureQueue {
  bool holds(String lectureId);

  /// The class after [lectureId], which it [holds]; null at its end, where
  /// playback stops.
  Future<Lecture?> after(String lectureId);

  /// The listener chose a class from elsewhere: the queue [holds] nothing
  /// until it is gone on with.
  void leave();
}

/// The app's queue; none by default. A feature package overrides it.
final lectureQueueProvider = Provider<LectureQueue?>((ref) => null);

/// What plays after [finished], and the series it is played in: the queue's
/// next while the listener goes through one, else the shell's. Autoplay and
/// automatic downloads both ask this, so that they agree.
Future<(Lecture, String?)?> nextLecture(
  Ref ref,
  Lecture finished, {
  String? seriesId,
}) async {
  final queue = ref.read(lectureQueueProvider);
  if (queue != null && queue.holds(finished.id)) {
    final next = await queue.after(finished.id);
    return next == null ? null : (next, null);
  }
  return ref
      .read(nextLectureResolverProvider)
      .findNext(finished, seriesId: seriesId);
}
