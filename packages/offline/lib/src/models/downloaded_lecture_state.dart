import 'downloaded_lecture.dart';

extension DownloadedLectureState on DownloadedLecture {
  /// Queued or running: the record has a task and no finished file yet.
  bool get isInProgress => taskId != null;

  /// Finished: the file is on the device.
  bool get isFinished => taskId == null;
}
