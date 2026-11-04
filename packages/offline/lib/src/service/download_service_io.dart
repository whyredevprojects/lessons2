import 'dart:async';
import 'dart:io';
import 'package:background_downloader/background_downloader.dart';
import 'package:data_models/data_models.dart';
import '../models/downloaded_lecture.dart';
import '../models/downloaded_lecture_state.dart';
import '../repository/download_repository.dart';
import '../repository/download_settings_repository.dart';
import 'download_request.dart';
import 'download_service.dart';
import 'folder_name.dart';

DownloadService createDownloadService({
  required DownloadRepository downloadRepository,
  required DownloadSettingsRepository settingsRepository,
}) => IoDownloadService(
  downloadRepository: downloadRepository,
  settingsRepository: settingsRepository,
);

// FileDownloader().updates is a single-subscription stream for the process
// lifetime. We relay it through a broadcast controller so multiple
// IoDownloadService instances (e.g. across tests) can each subscribe without
// triggering "already listened to".
final _updatesRelay = StreamController<TaskUpdate>.broadcast();
StreamSubscription<TaskUpdate>? _updatesRelaySource;

void _ensureRelayActive() {
  if (_updatesRelaySource == null) {
    _updatesRelaySource = FileDownloader().updates.listen(
      _updatesRelay.add,
      onError: _updatesRelay.addError,
      // Don't close the broadcast relay — just allow re-subscription next time.
      onDone: () {
        _updatesRelaySource = null;
      },
    );
  }
}

class IoDownloadService implements DownloadService {
  IoDownloadService({
    required DownloadRepository downloadRepository,
    required DownloadSettingsRepository settingsRepository,
  }) : _downloads = downloadRepository,
       _settings = settingsRepository;

  final DownloadRepository _downloads;

  final DownloadSettingsRepository _settings;

  StreamSubscription<TaskUpdate>? _updatesSubscription;

  @override
  Future<void> dispose() async {
    await _updatesSubscription?.cancel();
    _updatesSubscription = null;
  }

  /// Completes when [init] has finished: tracking is on and stale records
  /// are pruned. Calls that start or stop downloads wait for it, so a task
  /// is never enqueued before the downloader records it.
  final _ready = Completer<void>();

  @override
  Future<void> init() async {
    // Records in progress before anything below can add more.
    final inProgress = _downloads
        .getAll()
        .where((d) => d.isInProgress)
        .toList();
    try {
      // A folder picked before folders were kept across restarts (no stored
      // name) has lost its permission on Android: go back to app storage
      // until the user picks one again.
      if (_settings.getLocationUri() != null &&
          _settings.getLocationName() == null) {
        await _settings.clearLocationUri();
      }
      await _updatesSubscription?.cancel();
      _ensureRelayActive();
      _updatesSubscription = _updatesRelay.stream.listen(_handleUpdate);

      // Record tasks in the downloader's database, so they can be found
      // after a restart (must follow the listen above). Not with the
      // package's own "file arrived" check: it asks every unfinished task
      // for a file path, which throws for a picked folder on iOS and would
      // stop the rest of start-up; _reconcile does that check instead.
      await _step(
        () => FileDownloader().trackTasks(markDownloadedComplete: false),
      );
      // Replay updates held while the app was in the background.
      await _step(FileDownloader().resumeFromBackground);
      // Reschedule tasks the OS killed, once start-up has settled.
      Timer(
        const Duration(seconds: 5),
        () => _step(FileDownloader().rescheduleKilledTasks),
      );
      // Keep the database bounded. Count only, not age: a queued task can
      // wait days for Wi-Fi.
      await _step(
        () async => FileDownloader().database.cleanUp(maxRecordCount: 500),
      );

      final queued = {
        for (final t in await FileDownloader().allTasks()) t.taskId,
      };
      for (final d in inProgress) {
        await _reconcile(d, queued);
      }
    } finally {
      if (!_ready.isCompleted) _ready.complete();
    }
  }

  /// Settles a record left in progress by an earlier run: kept while its
  /// task is queued or running, finished or dropped by the task's recorded
  /// final state, dropped when the downloader doesn't know the task.
  Future<void> _reconcile(DownloadedLecture d, Set<String> queued) async {
    final taskId = d.taskId!;
    final record = await FileDownloader().database.recordForId(taskId);
    if (record != null && record.status.isFinalState) {
      await _handleUpdate(TaskStatusUpdate(record.task, record.status));
      return;
    }
    if (record != null && record.task is! UriTask) {
      // A file in app storage that arrived while the app wasn't running.
      try {
        if (await File(await record.task.filePath()).exists()) {
          await _handleUpdate(
            TaskStatusUpdate(record.task, TaskStatus.complete),
          );
          return;
        }
      } on Object {
        // fall through
      }
    }
    if (queued.contains(taskId)) return;
    if (record == null) await _deleteIfCurrent(d.lectureId, taskId);
  }

  /// Runs one start-up step; a failing step must not stop the others.
  Future<void> _step(Future<void> Function() step) async {
    try {
      await step();
    } on Object {
      // logged by the package; carry on
    }
  }

  /// Queues [task] for [lectureId]'s record, dropping the record when the
  /// downloader refuses it (else it would show as downloading for ever).
  Future<void> _enqueue(String lectureId, DownloadTask task) async {
    var queued = false;
    try {
      queued = await FileDownloader().enqueue(task);
    } on Object {
      queued = false;
    }
    if (!queued) await _deleteIfCurrent(lectureId, task.taskId);
  }

  @override
  bool get supportsCustomLocation => Platform.isAndroid || Platform.isIOS;

  @override
  Future<bool> pickLocation() async {
    if (!supportsCustomLocation) return false;
    final Uri? uri;
    try {
      // A persisted permission keeps the folder usable after a restart
      // (Android takes a persistable grant; iOS returns a bookmark).
      uri = await FileDownloader().uri.pickDirectory(
        persistedUriPermission: true,
      );
    } on Object {
      return false;
    }
    if (uri == null) return false;
    await _settings.setLocation(uri.toString(), name: await _folderName(uri));
    return true;
  }

  /// A short name for a picked folder (iOS bookmarks are resolved first).
  Future<String> _folderName(Uri uri) async {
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

  /// Automatic downloads queue behind the user's (0 is first, 5 the
  /// default). The package notes priority is honoured unevenly across
  /// platforms.
  static const _autoPriority = 8;

  @override
  Future<void> download(
    Lecture lecture, {
    bool auto = false,
    bool wifiOnly = false,
  }) async {
    await _ready.future;
    final existing = _downloads.get(lecture.id);
    switch (downloadActionFor(existing, auto: auto)) {
      case DownloadAction.none:
        return;
      case DownloadAction.touch:
        await _downloads.save(existing!.copyWith(lastUsedAt: DateTime.now()));
        return;
      case DownloadAction.promote:
        await _promote(lecture, existing!);
        return;
      case DownloadAction.create:
        break;
    }
    final media = lecture.playableMedia;
    if (media == null) return;

    // Automatic downloads are a rotating cache: always in app storage.
    final locationUri = auto || !supportsCustomLocation
        ? null
        : _settings.getLocationUri();
    final task = _taskFor(
      lecture,
      media,
      locationUri: locationUri,
      auto: auto,
      wifiOnly: wifiOnly,
    );

    // isAuto is on the first record saved: setting it later would race the
    // task's updates.
    await _downloads.save(
      DownloadedLecture(
        lectureId: lecture.id,
        title: lecture.title,
        filePath: '',
        downloadedAt: DateTime.now(),
        taskId: task.taskId,
        progress: 0.0,
        folderUri: locationUri,
        isAuto: auto,
        lastUsedAt: auto ? DateTime.now() : null,
      ),
    );

    if (locationUri != null) {
      // iOS: the picked folder is reachable only while activated.
      await _activateFolderUri(locationUri);
    }
    await _enqueue(lecture.id, task);
  }

  DownloadTask _taskFor(
    Lecture lecture,
    MediaRepresentation media, {
    required String? locationUri,
    required bool auto,
    required bool wifiOnly,
  }) {
    final filename = '${lecture.id}.mp3';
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
      baseDirectory: BaseDirectory.applicationDocuments,
      directory: 'lectures',
      updates: Updates.statusAndProgress,
      requiresWiFi: auto && wifiOnly,
      priority: auto ? _autoPriority : 5,
    );
  }

  /// Makes the automatic download [record] the user's. A finished one just
  /// changes hands (its file stays in app storage). One still waiting to
  /// start is queued again as the user's (no Wi-Fi wait, normal priority);
  /// one already running carries on.
  Future<void> _promote(Lecture lecture, DownloadedLecture record) async {
    final oldTaskId = record.taskId;
    if (oldTaskId == null) {
      await _downloads.save(record.copyWith(isAuto: false));
      return;
    }
    final status = (await FileDownloader().database.recordForId(
      oldTaskId,
    ))?.status;
    final fresh = _downloads.get(lecture.id);
    if (fresh == null || fresh.taskId != oldTaskId || !fresh.isAuto) {
      // Changed meanwhile (finished, removed, or already promoted): settle
      // from the current record.
      if (fresh != null && fresh.isAuto) await _promote(lecture, fresh);
      if (fresh == null) await download(lecture);
      return;
    }
    final media = lecture.playableMedia;
    if (status == TaskStatus.running || media == null) {
      await _downloads.save(fresh.copyWith(isAuto: false));
      return;
    }
    final task = _taskFor(
      lecture,
      media,
      locationUri: null,
      auto: false,
      wifiOnly: false,
    );
    await _replaceWaitingTask(
      fresh,
      task,
      (r) => r.copyWith(isAuto: false, downloadedAt: DateTime.now()),
      status: status,
    );
  }

  /// Puts [replacement] in place of [record]'s automatic task while that
  /// task is still waiting to start: saves [update] of the current record
  /// with the new task (progress 0), cancels the old task and queues the
  /// new one. Skips a running task and a record that changed meanwhile.
  /// [status] is the old task's database status when the caller has read
  /// it already.
  Future<void> _replaceWaitingTask(
    DownloadedLecture record,
    DownloadTask replacement,
    DownloadedLecture Function(DownloadedLecture fresh) update, {
    TaskStatus? status,
  }) async {
    final oldTaskId = record.taskId!;
    status ??= (await FileDownloader().database.recordForId(oldTaskId))?.status;
    if (status == TaskStatus.running) return;
    final fresh = _downloads.get(record.lectureId);
    if (fresh == null || fresh.taskId != oldTaskId || !fresh.isAuto) return;
    // Save the new task first: the old task's "canceled" update then finds
    // no record and is ignored.
    await _downloads.save(
      update(fresh).copyWith(taskId: replacement.taskId, progress: 0.0),
    );
    await FileDownloader().cancelTaskWithId(oldTaskId);
    await _enqueue(record.lectureId, replacement);
  }

  /// A fresh task id for [lectureId] (unique per call).
  static String _newTaskId(String lectureId) =>
      '${DateTime.now().microsecondsSinceEpoch}-$lectureId';

  @override
  List<DownloadedLecture> currentRecords() => _downloads.getAll();

  @override
  Future<void> removeAuto(String lectureId) async {
    await _ready.future;
    final record = _downloads.get(lectureId);
    // Checked and removed before any await: a Download tapped from here on
    // finds no record and starts the user's own download.
    if (record == null || !record.isAuto) return;
    await _remove(record, deleteFile: true);
  }

  @override
  Future<void> requeueWaitingAuto({required bool wifiOnly}) async {
    await _ready.future;
    for (final record in _downloads.getAll()) {
      final taskId = record.taskId;
      if (!record.isAuto || taskId == null) continue;
      final task = await FileDownloader().taskForId(taskId);
      if (task == null || task.requiresWiFi == wifiOnly) continue;
      final replacement = (task as DownloadTask).copyWith(
        taskId: _newTaskId(record.lectureId),
        requiresWiFi: wifiOnly,
      );
      await _replaceWaitingTask(record, replacement, (r) => r);
    }
  }

  @override
  Future<void> cancel(String lectureId) async {
    await _ready.future;
    final record = _downloads.get(lectureId);
    if (record == null || !record.isInProgress) return;
    await _remove(record, deleteFile: false);
  }

  @override
  Future<void> delete(String lectureId) async {
    await _ready.future;
    final record = _downloads.get(lectureId);
    if (record == null) return;
    await _remove(record, deleteFile: true);
  }

  /// Removes [record]: drops it before any await (nothing acting on it from
  /// then on finds it), then cancels its task if it is in progress, or
  /// else, with [deleteFile], deletes its file. A file in a picked folder
  /// is left when [keepPickedFolderFile] is set.
  Future<void> _remove(
    DownloadedLecture record, {
    required bool deleteFile,
    bool keepPickedFolderFile = false,
  }) async {
    final removed = _downloads.delete(record.lectureId);
    try {
      if (record.isInProgress) {
        await FileDownloader().cancelTaskWithId(record.taskId!);
      } else if (!deleteFile) {
        // nothing more to do
      } else if (record.fileUri != null) {
        if (!keepPickedFolderFile) {
          await _activateFolder(record);
          await FileDownloader().uri.deleteFile(Uri.parse(record.fileUri!));
        }
      } else {
        final path = await _existingPath(record);
        if (path != null) await File(path).delete();
      }
    } on Object {
      // The file is already gone or out of reach; the record is removed.
    } finally {
      await removed;
    }
  }

  @override
  Future<Uri?> localUri(String lectureId) async {
    final record = _downloads.get(lectureId);
    if (record == null || record.isInProgress) return null;
    final Uri uri;
    if (record.fileUri != null) {
      uri = Uri.parse(record.fileUri!);
      await _activateFolder(record);
    } else if (record.filePath.isNotEmpty) {
      final path = await _existingPath(record);
      if (path == null) {
        await _dropIfUnchanged(record);
        return null;
      }
      return Uri.file(path);
    } else {
      return null;
    }
    // A content:// file can't be checked from here; the player reports it.
    if (uri.scheme == 'file' && !File.fromUri(uri).existsSync()) {
      // Removed outside the app (storage cleared, file deleted): forget the
      // download so the class streams and shows as not downloaded.
      await _dropIfUnchanged(record);
      return null;
    }
    return uri;
  }

  Future<void> _dropIfUnchanged(DownloadedLecture record) async {
    if (_downloads.get(record.lectureId) == record) {
      await _downloads.delete(record.lectureId);
    }
  }

  /// Where [record]'s app-storage file is now, or null when it's gone. iOS
  /// moves the app's folders on updates, so a stored absolute path can go
  /// stale while the file is still in app documents: look there too, and
  /// store the new path.
  Future<String?> _existingPath(DownloadedLecture record) async {
    final stored = record.filePath;
    if (stored.isEmpty) return null;
    if (await File(stored).exists()) return stored;
    try {
      final moved = await DownloadTask(
        url: 'https://localhost/',
        filename: stored.split(Platform.pathSeparator).last,
        baseDirectory: BaseDirectory.applicationDocuments,
        directory: 'lectures',
      ).filePath();
      if (moved == stored || !await File(moved).exists()) return null;
      final fresh = _downloads.get(record.lectureId);
      if (fresh == record) {
        await _downloads.save(fresh!.copyWith(filePath: moved));
      }
      return moved;
    } on Object {
      return null;
    }
  }

  @override
  Future<void> forgetUnplayable(String lectureId) async {
    final record = _downloads.get(lectureId);
    if (record == null || !record.isFinished) return;
    // The user's folder: leave the file (it is theirs, and may just be
    // unreachable).
    await _remove(record, deleteFile: true, keepPickedFolderFile: true);
  }

  /// Regains access to the picked folder [record] was saved into. Needed on
  /// iOS, where a picked folder is reachable only while "activated"; a
  /// no-op elsewhere.
  Future<void> _activateFolder(DownloadedLecture record) async {
    final folder = record.folderUri;
    if (folder != null) await _activateFolderUri(folder);
  }

  Future<void> _activateFolderUri(String folder) async {
    try {
      await FileDownloader().uri.activate(Uri.parse(folder));
    } on Object {
      // Access lost (folder removed, permission revoked): the file check or
      // the player reports it.
    }
  }

  Future<void> _handleUpdate(TaskUpdate update) async {
    DownloadedLecture? existing() {
      for (final d in _downloads.getAll()) {
        if (d.taskId == update.task.taskId) return d;
      }
      return null;
    }

    if (update is TaskProgressUpdate) {
      final e = existing();
      if (e == null) return;
      await _downloads.save(e.copyWith(progress: update.progress));
    } else if (update is TaskStatusUpdate) {
      final e = existing();
      if (e == null) {
        if (update.status == TaskStatus.complete) {
          await _discardOrphan(update.task);
        }
        return;
      }
      switch (update.status) {
        case TaskStatus.complete:
          await _complete(e.lectureId, update.task);
        case TaskStatus.failed:
        case TaskStatus.canceled:
        case TaskStatus.notFound:
          await _downloads.delete(e.lectureId);
        default:
          break;
      }
    }
  }

  /// Deletes the file of a task that finished after its record went (it was
  /// cancelled or removed just as it completed), unless another download of
  /// the class now holds the record (its own task writes the same file).
  Future<void> _discardOrphan(Task task) async {
    final name = task.filename;
    if (!name.endsWith('.mp3')) return;
    final lectureId = name.substring(0, name.length - '.mp3'.length);
    if (_downloads.get(lectureId) != null) return;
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

  /// Finishes [lectureId]'s record with where [task] saved its file.
  Future<void> _complete(String lectureId, Task task) async {
    var filePath = '';
    String? fileUri;
    if (task is UriTask) {
      // Saved to a picked folder: the update's task carries the file's URI
      // (a content:// URI on Android, which has no file path).
      fileUri = (task as UriTask).fileUri?.toString();
    } else {
      try {
        filePath = await task.filePath();
      } on Object {
        // left empty: dropped below
      }
    }
    // Re-read after the await: the record may have changed meanwhile (or
    // been removed, or given a new task), and saving the earlier copy would
    // undo that change.
    final fresh = _downloads.get(lectureId);
    if (fresh == null || fresh.taskId != task.taskId) return;
    if (filePath.isEmpty && fileUri == null) {
      // No usable location: drop the record rather than leave it "in
      // progress" for ever.
      await _downloads.delete(lectureId);
      return;
    }
    await _downloads.save(
      fresh.copyWith(
        filePath: filePath,
        fileUri: fileUri,
        taskId: null,
        progress: null,
      ),
    );
  }

  /// Deletes [lectureId]'s record if it still belongs to [taskId].
  Future<void> _deleteIfCurrent(String lectureId, String taskId) async {
    if (_downloads.get(lectureId)?.taskId == taskId) {
      await _downloads.delete(lectureId);
    }
  }
}
