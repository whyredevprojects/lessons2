import 'dart:async';
import 'dart:io';
import 'package:background_downloader/background_downloader.dart';
import 'package:data_models/data_models.dart';
import '../models/downloaded_lecture.dart';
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
    required this.downloadRepository,
    required this.settingsRepository,
  });

  @override
  final DownloadRepository downloadRepository;

  @override
  final DownloadSettingsRepository settingsRepository;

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
    final inProgress = downloadRepository
        .getAll()
        .where((d) => d.taskId != null)
        .toList();
    try {
      // A folder picked before folders were kept across restarts (no stored
      // name) has lost its permission on Android: go back to app storage
      // until the user picks one again.
      if (settingsRepository.getLocationUri() != null &&
          settingsRepository.getLocationName() == null) {
        await settingsRepository.clearLocationUri();
      }
      await _updatesSubscription?.cancel();
      _ensureRelayActive();
      _updatesSubscription = _updatesRelay.stream.listen(_handleUpdate);

      // Record tasks in the downloader's database, so they can be found
      // after a restart; report tasks whose file arrived while the app was
      // not running as complete; replay updates held while it was in the
      // background; reschedule tasks the OS killed. Must follow the listen
      // above.
      await FileDownloader().start();
      // Keep the database bounded. Count only, not age: a queued task can
      // wait days for Wi-Fi.
      FileDownloader().database.cleanUp(maxRecordCount: 500);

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
    if (queued.contains(taskId)) return;
    final record = await FileDownloader().database.recordForId(taskId);
    if (record == null) {
      await _deleteIfCurrent(d.lectureId, taskId);
    } else if (record.status.isFinalState) {
      await _handleUpdate(TaskStatusUpdate(record.task, record.status));
    }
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
    await settingsRepository.setLocation(
      uri.toString(),
      name: await _folderName(uri),
    );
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
    final existing = downloadRepository.get(lecture.id);
    switch (downloadActionFor(existing, auto: auto)) {
      case DownloadAction.none:
        return;
      case DownloadAction.touch:
        await downloadRepository.save(
          existing!.copyWith(lastUsedAt: DateTime.now()),
        );
        return;
      case DownloadAction.promote:
        await _promote(lecture, existing!);
        return;
      case DownloadAction.create:
        break;
    }
    if (lecture.representations.isEmpty) return;

    // Automatic downloads are a rotating cache: always in app storage.
    final locationUri = auto || !supportsCustomLocation
        ? null
        : settingsRepository.getLocationUri();
    final task = _taskFor(
      lecture,
      locationUri: locationUri,
      auto: auto,
      wifiOnly: wifiOnly,
    );

    // isAuto is on the first record saved: setting it later would race the
    // task's updates.
    await downloadRepository.save(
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

    await FileDownloader().enqueue(task);
  }

  DownloadTask _taskFor(
    Lecture lecture, {
    required String? locationUri,
    required bool auto,
    required bool wifiOnly,
  }) {
    final media = lecture.representations.firstWhere(
      (m) => m.type == 'audio',
      orElse: () => lecture.representations.first,
    );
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
      await downloadRepository.save(record.copyWith(isAuto: false));
      return;
    }
    final status = (await FileDownloader().database.recordForId(
      oldTaskId,
    ))?.status;
    final fresh = downloadRepository.get(lecture.id);
    if (fresh == null || fresh.taskId != oldTaskId || !fresh.isAuto) {
      // Changed meanwhile (finished, removed, or already promoted): settle
      // from the current record.
      if (fresh != null && fresh.isAuto) await _promote(lecture, fresh);
      if (fresh == null) await download(lecture);
      return;
    }
    if (status == TaskStatus.running || lecture.representations.isEmpty) {
      await downloadRepository.save(fresh.copyWith(isAuto: false));
      return;
    }
    final task = _taskFor(
      lecture,
      locationUri: null,
      auto: false,
      wifiOnly: false,
    );
    // Save the new task first: the old task's "canceled" update then finds
    // no record and is ignored.
    await downloadRepository.save(
      fresh.copyWith(
        isAuto: false,
        taskId: task.taskId,
        progress: 0.0,
        downloadedAt: DateTime.now(),
      ),
    );
    await FileDownloader().cancelTaskWithId(oldTaskId);
    await FileDownloader().enqueue(task);
  }

  @override
  List<DownloadedLecture> currentRecords() => downloadRepository.getAll();

  @override
  Future<void> removeAuto(String lectureId) async {
    await _ready.future;
    final record = downloadRepository.get(lectureId);
    if (record == null || !record.isAuto) return;
    // Removed before any await: a Download tapped from here on finds no
    // record and starts the user's own download.
    final removed = downloadRepository.delete(lectureId);
    if (record.taskId != null) {
      await FileDownloader().cancelTaskWithId(record.taskId!);
    } else if (record.filePath.isNotEmpty) {
      try {
        final file = File(record.filePath);
        if (await file.exists()) await file.delete();
      } on Object {
        // already gone
      }
    }
    await removed;
  }

  @override
  Future<void> requeueWaitingAuto({required bool wifiOnly}) async {
    await _ready.future;
    for (final record in downloadRepository.getAll()) {
      final taskId = record.taskId;
      if (!record.isAuto || taskId == null) continue;
      final task = await FileDownloader().taskForId(taskId);
      if (task == null || task.requiresWiFi == wifiOnly) continue;
      final status = (await FileDownloader().database.recordForId(
        taskId,
      ))?.status;
      if (status == TaskStatus.running) continue;
      final fresh = downloadRepository.get(record.lectureId);
      if (fresh == null || fresh.taskId != taskId || !fresh.isAuto) continue;
      final replacement = (task as DownloadTask).copyWith(
        taskId: '${DateTime.now().microsecondsSinceEpoch}-${record.lectureId}',
        requiresWiFi: wifiOnly,
      );
      await downloadRepository.save(
        fresh.copyWith(taskId: replacement.taskId, progress: 0.0),
      );
      await FileDownloader().cancelTaskWithId(taskId);
      await FileDownloader().enqueue(replacement);
    }
  }

  @override
  Future<void> cancel(String lectureId) async {
    await _ready.future;
    final record = downloadRepository.get(lectureId);
    if (record?.taskId != null) {
      await FileDownloader().cancelTaskWithId(record!.taskId!);
    }
    await downloadRepository.delete(lectureId);
  }

  @override
  Future<void> delete(String lectureId) async {
    final record = downloadRepository.get(lectureId);
    if (record == null) return;
    // Drop the record first: nothing reads it while the file goes.
    await downloadRepository.delete(lectureId);
    if (record.taskId != null) return;
    try {
      if (record.fileUri != null) {
        await _activateFolder(record);
        await FileDownloader().uri.deleteFile(Uri.parse(record.fileUri!));
      } else if (record.filePath.isNotEmpty) {
        final file = File(record.filePath);
        if (await file.exists()) await file.delete();
      }
    } on Object {
      // The file is already gone or out of reach; the record is removed.
    }
  }

  @override
  Future<Uri?> localUri(String lectureId) async {
    final record = downloadRepository.get(lectureId);
    if (record == null || record.taskId != null) return null;
    final Uri uri;
    if (record.fileUri != null) {
      uri = Uri.parse(record.fileUri!);
      await _activateFolder(record);
    } else if (record.filePath.isNotEmpty) {
      uri = Uri.file(record.filePath);
    } else {
      return null;
    }
    // A content:// file can't be checked from here; the player reports it.
    if (uri.scheme == 'file' && !File.fromUri(uri).existsSync()) {
      // Removed outside the app (storage cleared, file deleted): forget the
      // download so the class streams and shows as not downloaded.
      if (downloadRepository.get(lectureId) == record) {
        await downloadRepository.delete(lectureId);
      }
      return null;
    }
    return uri;
  }

  /// Regains access to the picked folder [record] was saved into. Needed on
  /// iOS, where a picked folder is reachable only while "activated"; a
  /// no-op elsewhere.
  Future<void> _activateFolder(DownloadedLecture record) async {
    final folder = record.folderUri;
    if (folder == null) return;
    try {
      await FileDownloader().uri.activate(Uri.parse(folder));
    } on Object {
      // Access lost (folder removed, permission revoked): the file check or
      // the player reports it.
    }
  }

  Future<void> _handleUpdate(TaskUpdate update) async {
    DownloadedLecture? existing() {
      for (final d in downloadRepository.getAll()) {
        if (d.taskId == update.task.taskId) return d;
      }
      return null;
    }

    if (update is TaskProgressUpdate) {
      final e = existing();
      if (e == null) return;
      await downloadRepository.save(e.copyWith(progress: update.progress));
    } else if (update is TaskStatusUpdate) {
      final e = existing();
      if (e == null) return;
      switch (update.status) {
        case TaskStatus.complete:
          await _complete(e.lectureId, update.task);
        case TaskStatus.failed:
        case TaskStatus.canceled:
        case TaskStatus.notFound:
          await downloadRepository.delete(e.lectureId);
        default:
          break;
      }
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
    final fresh = downloadRepository.get(lectureId);
    if (fresh == null || fresh.taskId != task.taskId) return;
    if (filePath.isEmpty && fileUri == null) {
      // No usable location: drop the record rather than leave it "in
      // progress" for ever.
      await downloadRepository.delete(lectureId);
      return;
    }
    await downloadRepository.save(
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
    if (downloadRepository.get(lectureId)?.taskId == taskId) {
      await downloadRepository.delete(lectureId);
    }
  }
}
