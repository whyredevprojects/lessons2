import 'dart:io';

import 'package:background_downloader/background_downloader.dart';

import '../models/downloaded_lecture.dart';
import '../repository/download_repository.dart';
import 'folder_name.dart';

/// Where downloads in app storage live: the app documents directory (the
/// sanctioned location, macOS sandboxing included), under [appStorageDirectory].
const appStorageBase = BaseDirectory.applicationDocuments;

/// The subdirectory of [appStorageBase] that holds app-storage downloads.
const appStorageDirectory = 'lectures';

/// Finding, reaching and deleting the files of download records.
class DownloadFiles {
  DownloadFiles(this._downloads);

  final DownloadRepository _downloads;

  /// Where a file named [filename] lands in app storage today.
  Future<String> appStoragePath(String filename) async {
    final base = await Task.baseDirectoryPath(appStorageBase);
    final sep = Platform.pathSeparator;
    return '$base$sep$appStorageDirectory$sep$filename';
  }

  /// Where [record]'s app-storage file is now, or null when it's gone. iOS
  /// moves the app's folders on updates, so a stored absolute path can go
  /// stale while the file is still in app documents: look there too, and
  /// store the new path.
  Future<String?> existingPath(DownloadedLecture record) async {
    final stored = record.filePath;
    if (stored.isEmpty) return null;
    if (await File(stored).exists()) return stored;
    try {
      final moved = await appStoragePath(
        stored.split(Platform.pathSeparator).last,
      );
      if (moved == stored || !await File(moved).exists()) return null;
      // Re-read after the awaits: save the new path only over the very
      // record we looked at, never over a newer one.
      final fresh = _downloads.get(record.lectureId);
      if (fresh == record) {
        await _downloads.save(fresh!.copyWith(filePath: moved));
      }
      return moved;
    } on Object {
      return null;
    }
  }

  /// Regains access to the picked folder [record] was saved into. Needed on
  /// iOS, where a picked folder is reachable only while "activated"; a
  /// no-op elsewhere.
  Future<void> activateFolder(DownloadedLecture record) async {
    final folder = record.folderUri;
    if (folder != null) await activateFolderUri(folder);
  }

  Future<void> activateFolderUri(String folder) async {
    try {
      await FileDownloader().uri.activate(Uri.parse(folder));
    } on Object {
      // Access lost (folder removed, permission revoked): the file check or
      // the player reports it.
    }
  }

  /// Deletes [record]'s file, in app storage or in a picked folder; a file
  /// in a picked folder is left when [keepPickedFolderFile] is set. A file
  /// already gone or out of reach is ignored.
  Future<void> deleteFileOf(
    DownloadedLecture record, {
    bool keepPickedFolderFile = false,
  }) async {
    try {
      if (record.fileUri != null) {
        if (keepPickedFolderFile) return;
        await activateFolder(record);
        await FileDownloader().uri.deleteFile(Uri.parse(record.fileUri!));
      } else {
        final path = await existingPath(record);
        if (path != null) await File(path).delete();
      }
    } on Object {
      // already gone or out of reach
    }
  }

  /// Deletes the file [task] wrote, if any (a task whose record is gone).
  Future<void> deleteFileOfTask(Task task) async {
    try {
      if (task is UriTask) {
        final uri = (task as UriTask).fileUri;
        if (uri != null) await FileDownloader().uri.deleteFile(uri);
      } else {
        final file = File(await task.filePath());
        if (await file.exists()) await file.delete();
      }
    } on Object {
      // nothing to delete
    }
  }

  /// A short name for a picked folder (iOS bookmarks are resolved first).
  Future<String> folderName(Uri uri) async {
    if (uri.scheme == 'content') return contentFolderName(uri);
    Uri resolved = uri;
    try {
      resolved = await FileDownloader().uri.activate(uri) ?? uri;
    } on Object {
      // keep the URI as picked
    }
    final segments = resolved.pathSegments.where((s) => s.isNotEmpty);
    return segments.isEmpty ? 'Picked folder' : segments.last;
  }

  /// Where the finished [task] saved its file: a path in app storage, or
  /// for a picked folder the file's URI that the update's task carries (a
  /// content:// URI on Android, which has no file path). Both empty when
  /// the location can't be read.
  Future<({String filePath, String? fileUri})> savedLocation(Task task) async {
    if (task is UriTask) {
      return (filePath: '', fileUri: (task as UriTask).fileUri?.toString());
    }
    try {
      return (filePath: await task.filePath(), fileUri: null);
    } on Object {
      return (filePath: '', fileUri: null);
    }
  }
}
