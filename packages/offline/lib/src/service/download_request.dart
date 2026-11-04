import '../models/downloaded_lecture.dart';

/// What a `download` call does, given the lecture's existing record.
enum DownloadAction {
  /// No record: start a download.
  create,

  /// The user asked for an automatic download: make it theirs (it is then
  /// shown, and never removed automatically).
  promote,

  /// An automatic download wanted again: mark it as just used.
  touch,

  /// Already the user's: nothing to do.
  none,
}

/// The rule every [DownloadService] follows for `download(lecture, auto:)`.
DownloadAction downloadActionFor(
  DownloadedLecture? existing, {
  required bool auto,
}) {
  if (existing == null) return DownloadAction.create;
  if (!existing.isAuto) return DownloadAction.none;
  return auto ? DownloadAction.touch : DownloadAction.promote;
}
