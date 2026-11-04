import 'package:background_downloader/background_downloader.dart';
import 'package:data_models/data_models.dart';

import 'download_files_io.dart';

/// The user's downloads queue at the package's default priority (0 is
/// first).
const userPriority = 5;

/// Automatic downloads queue behind the user's. The package notes priority
/// is honoured unevenly across platforms.
const autoPriority = 8;

const _extension = '.mp3';

/// The file name a download of [lectureId] is saved under.
String filenameFor(String lectureId) => '$lectureId$_extension';

/// The lecture a download file named [name] belongs to, or null for a name
/// [filenameFor] doesn't make.
String? lectureIdOfFilename(String name) => name.endsWith(_extension)
    ? name.substring(0, name.length - _extension.length)
    : null;

/// A fresh task id for [lectureId] (unique per call).
String newTaskId(String lectureId) =>
    '${DateTime.now().microsecondsSinceEpoch}-$lectureId';

/// The task that downloads [lecture]'s playable media: into the picked
/// folder [locationUri] when given, else into app storage, queued as
/// automatic ([auto], optionally waiting for Wi-Fi) or as the user's. Null
/// when the lecture has nothing to play.
DownloadTask? taskFor(
  Lecture lecture, {
  String? locationUri,
  bool auto = false,
  bool wifiOnly = false,
}) {
  final media = lecture.playableMedia;
  if (media == null) return null;
  final filename = filenameFor(lecture.id);
  if (locationUri != null) {
    return UriDownloadTask(
      url: media.url,
      filename: filename,
      directoryUri: Uri.parse(locationUri),
      updates: Updates.statusAndProgress,
    );
  }
  return DownloadTask(
    url: media.url,
    filename: filename,
    baseDirectory: appStorageBase,
    directory: appStorageDirectory,
    updates: Updates.statusAndProgress,
    requiresWiFi: auto && wifiOnly,
    priority: auto ? autoPriority : userPriority,
  );
}
