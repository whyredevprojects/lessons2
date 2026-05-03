import 'package:data_models/data_models.dart';

class CompletionEngine {
  /// Fraction 0.0–1.0. Returns 0.0 if [allLectureIds] is empty.
  static double completionPercent(
    List<String> allLectureIds,
    Set<String> completedIds,
  ) {
    if (allLectureIds.isEmpty) return 0.0;
    final completedInScope =
        allLectureIds.where(completedIds.contains).length;
    return completedInScope / allLectureIds.length;
  }

  /// Sum of [Lecture.durationSeconds] across completed lectures.
  static Duration totalListenedDuration(List<Lecture> completedLectures) =>
      completedLectures.fold(
        Duration.zero,
        (total, l) => total + Duration(seconds: l.durationSeconds.round()),
      );

  /// First lecture in [orderedLectures] not in [completedIds]. Null if all
  /// are complete or list is empty.
  static Lecture? nextUnplayed(
    List<Lecture> orderedLectures,
    Set<String> completedIds,
  ) => orderedLectures.where((l) => !completedIds.contains(l.id)).firstOrNull;
}
