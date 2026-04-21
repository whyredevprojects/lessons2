import 'package:freezed_annotation/freezed_annotation.dart';

part 'downloaded_lecture.freezed.dart';

@freezed
abstract class DownloadedLecture with _$DownloadedLecture {
  const factory DownloadedLecture({
    required String lectureId,
    required String title,
    required String filePath,
    required DateTime downloadedAt,
    String? taskId,
    double? progress,
  }) = _DownloadedLecture;
}
