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

    /// Downloaded automatically (ahead of listening) rather than by the
    /// user. Automatic downloads are hidden from the UI, kept up to a limit
    /// and removed oldest first; a user's Download turns one into theirs.
    @Default(false) bool isAuto,

    /// When an automatic download was last wanted (listened to, or due up
    /// next); falls back to [downloadedAt]. Picks which go first.
    DateTime? lastUsedAt,

    /// The `MediaRepresentation.version` of the file; null for the
    /// original. It plays as saved, whatever is preferred later.
    String? audioVersion,
  }) = _DownloadedLecture;
}
