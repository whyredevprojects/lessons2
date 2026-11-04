import 'package:freezed_annotation/freezed_annotation.dart';

part 'downloaded_lecture.freezed.dart';

@freezed
abstract class DownloadedLecture with _$DownloadedLecture {
  const factory DownloadedLecture({
    required String lectureId,
    required String title,

    /// The file in app storage; empty for a download saved to a folder the
    /// user picked (see [fileUri]) and while in progress.
    required String filePath,
    required DateTime downloadedAt,
    String? taskId,
    double? progress,

    /// The file in a folder the user picked (`content://` on Android, a
    /// `file://` URL on iOS). Set instead of [filePath] once finished.
    String? fileUri,

    /// The picked folder the download was saved into, as stored when picked.
    /// On iOS access to [fileUri] is regained through it.
    String? folderUri,
  }) = _DownloadedLecture;
}
