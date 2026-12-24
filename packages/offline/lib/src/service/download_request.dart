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

  /// An automatic download of another audio version than the one wanted
  /// now: remove it and start again.
  replace,

  /// Already the user's: nothing to do.
  none,
}

/// The rule every [DownloadService] follows for `download(lecture, auto:)`;
/// [audioVersion] is the version it would download now.
DownloadAction downloadActionFor(
  DownloadedLecture? existing, {
  required bool auto,
  required String? audioVersion,
}) {
  if (existing == null) return DownloadAction.create;
  if (!existing.isAuto) return DownloadAction.none;
  if (existing.audioVersion != audioVersion) return DownloadAction.replace;
  return auto ? DownloadAction.touch : DownloadAction.promote;
}
