import 'dart:async';
import 'dart:io';
import 'package:background_downloader/background_downloader.dart';
import 'package:data_models/data_models.dart';
import '../models/downloaded_lecture.dart';
import '../repository/download_repository.dart';
import '../repository/download_settings_repository.dart';
import 'download_service.dart';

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
  Future<void> download(Lecture lecture) async {
    await _ready.future;
    if (downloadRepository.get(lecture.id) != null) return;

    final media = lecture.representations.firstWhere(
      (m) => m.type == 'audio',
      orElse: () => lecture.representations.first,
    );

    final locationUri = settingsRepository.getLocationUri();
    final filename = '${lecture.id}.mp3';

    late final DownloadTask task;
    if (locationUri != null && (Platform.isAndroid || Platform.isIOS)) {
      task = UriDownloadTask(
        url: media.url,
        filename: filename,
        directoryUri: Uri.parse(locationUri),
        updates: Updates.statusAndProgress,
      );
    } else {
      task = DownloadTask(
        url: media.url,
        filename: filename,
        baseDirectory: BaseDirectory.applicationDocuments,
        directory: 'lectures',
        updates: Updates.statusAndProgress,
      );
    }

    await downloadRepository.save(
      DownloadedLecture(
        lectureId: lecture.id,
        title: lecture.title,
        filePath: '',
        downloadedAt: DateTime.now(),
        taskId: task.taskId,
        progress: 0.0,
      ),
    );

    await FileDownloader().enqueue(task);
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
    if (record != null && record.taskId == null && record.filePath.isNotEmpty) {
      try {
        final file = File(record.filePath);
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
    await downloadRepository.delete(lectureId);
  }

  @override
  String? localPath(String lectureId) {
    final record = downloadRepository.get(lectureId);
    if (record == null || record.taskId != null || record.filePath.isEmpty) {
      return null;
    }
    if (!File(record.filePath).existsSync()) {
      // Removed outside the app (storage cleared, file deleted): forget the
      // download so the class streams and shows as not downloaded.
      unawaited(downloadRepository.delete(lectureId));
      return null;
    }
    return record.filePath;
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
          final String path;
          try {
            path = await update.task.filePath();
          } on Object {
            // No usable path: drop the record rather than leave it "in
            // progress" for ever.
            await _deleteIfCurrent(e.lectureId, update.task.taskId);
            return;
          }
          // Re-read after the await: the record may have changed meanwhile
          // (or been removed, or given a new task), and saving the earlier
          // copy would undo that change.
          final fresh = downloadRepository.get(e.lectureId);
          if (fresh == null || fresh.taskId != update.task.taskId) return;
          await downloadRepository.save(
            fresh.copyWith(filePath: path, taskId: null, progress: null),
          );
        case TaskStatus.failed:
        case TaskStatus.canceled:
        case TaskStatus.notFound:
          await downloadRepository.delete(e.lectureId);
        default:
          break;
      }
    }
  }

  /// Deletes [lectureId]'s record if it still belongs to [taskId].
  Future<void> _deleteIfCurrent(String lectureId, String taskId) async {
    if (downloadRepository.get(lectureId)?.taskId == taskId) {
      await downloadRepository.delete(lectureId);
    }
  }
}
