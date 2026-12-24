// Exercises IoDownloadService at the plugin boundary: the real
// background_downloader Dart side (in-memory database, Android method
// channel faked), the real Hive boxes and real files under a temp folder.
//
// Uses test(), not testWidgets: init() starts a real 5 s Timer and the
// downloader decodes tasks with compute().
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:offline/offline.dart';

/// The downloader's database, kept in memory. `retrieveAllTaskRecords`
/// always answers empty: it is only read by the package's clean-up and by
/// `rescheduleKilledTasks` (run by a 5 s timer after each init), which would
/// otherwise re-enqueue a previous test's tasks in the middle of a later one.
/// The service itself reads records one at a time (`recordForId`).
class _MemoryStorage implements PersistentStorage {
  final records = <String, TaskRecord>{};
  final paused = <String, Task>{};

  @override
  (String, int) get currentDatabaseVersion => ('Memory', 1);

  @override
  Future<(String, int)> get storedDatabaseVersion async => ('Memory', 1);

  @override
  Future<void> initialize() async {}

  @override
  Future<void> storeTaskRecord(TaskRecord record) async =>
      records[record.taskId] = record;

  @override
  Future<TaskRecord?> retrieveTaskRecord(String taskId) async =>
      records[taskId];

  @override
  Future<List<TaskRecord>> retrieveAllTaskRecords() async => [];

  @override
  Future<void> removeTaskRecord(String? taskId) async {
    if (taskId == null) {
      records.clear();
    } else {
      records.remove(taskId);
    }
  }

  @override
  Future<void> storePausedTask(Task task) async => paused[task.taskId] = task;

  @override
  Future<Task?> retrievePausedTask(String taskId) async => paused[taskId];

  @override
  Future<List<Task>> retrieveAllPausedTasks() async => paused.values.toList();

  @override
  Future<void> removePausedTask(String? taskId) async {
    if (taskId == null) {
      paused.clear();
    } else {
      paused.remove(taskId);
    }
  }

  @override
  Future<void> storeResumeData(ResumeData resumeData) async {}

  @override
  Future<ResumeData?> retrieveResumeData(String taskId) async => null;

  @override
  Future<List<ResumeData>> retrieveAllResumeData() async => [];

  @override
  Future<void> removeResumeData(String? taskId) async {}
}

/// The native side of the downloader (Android method channel).
class _FakeNative {
  final enqueued = <DownloadTask>[];
  final cancelled = <String>[];

  /// What `allTasks` answers: tasks queued or running natively.
  final queued = <Task>[];

  /// What `taskForId` answers.
  final known = <String, Task>{};

  /// What `enqueue` answers; an [Exception] is thrown instead.
  Object enqueueResult = true;

  /// When set, `allTasks` waits for it (holds init() before it settles).
  Completer<void>? allTasksGate;

  void reset() {
    enqueued.clear();
    cancelled.clear();
    queued.clear();
    known.clear();
    enqueueResult = true;
    allTasksGate = null;
  }

  Future<Object?> handle(MethodCall call) async {
    switch (call.method) {
      case 'enqueue':
        final args = call.arguments as List<Object?>;
        final task = Task.createFromJsonString(args.first! as String);
        final result = enqueueResult;
        if (result is Exception) {
          throw PlatformException(code: 'enqueue', message: '$result');
        }
        enqueued.add(task as DownloadTask);
        return result;
      case 'allTasks':
        await allTasksGate?.future;
        return [for (final t in queued) jsonEncode(t.toJson())];
      case 'cancelTasksWithIds':
        cancelled.addAll((call.arguments as List<Object?>).cast<String>());
        return true;
      case 'taskForId':
        final t = known[call.arguments as String];
        return t == null ? null : jsonEncode(t.toJson());
      case 'popResumeData':
      case 'popStatusUpdates':
      case 'popProgressUpdates':
        return '{}';
      default:
        return null;
    }
  }
}

/// path_provider's channel: app documents under [docs]; the temporary and
/// application-support folders can be held open by a gate, to stop
/// `task.filePath()` part way (each answer is cached by the downloader, so
/// each gate works once per test file).
class _FakePathProvider {
  _FakePathProvider(this.root);
  final Directory root;
  final gates = <String, Completer<void>>{};
  final reached = <String, Completer<void>>{};

  Future<Object?> handle(MethodCall call) async {
    reached[call.method]?.complete();
    await gates[call.method]?.future;
    return switch (call.method) {
      'getApplicationDocumentsDirectory' => '${root.path}/docs',
      'getTemporaryDirectory' => '${root.path}/tmp',
      'getApplicationSupportDirectory' => '${root.path}/support',
      _ => null,
    };
  }
}

Lecture _lecture(String id) => Lecture(
  id: id,
  title: 'Class $id',
  durationSeconds: 60,
  representations: [
    MediaRepresentation(
      id: '$id-a',
      url: 'https://cdn.example.com/$id.mp3',
      type: 'audio',
    ),
  ],
);

/// A task shaped like the ones the service enqueues.
DownloadTask _task(
  String lectureId, {
  String? taskId,
  bool requiresWiFi = false,
  int priority = 5,
  BaseDirectory baseDirectory = BaseDirectory.applicationDocuments,
}) => DownloadTask(
  taskId: taskId,
  url: 'https://cdn.example.com/$lectureId.mp3',
  filename: '$lectureId.mp3',
  baseDirectory: baseDirectory,
  directory: 'lectures',
  updates: Updates.statusAndProgress,
  requiresWiFi: requiresWiFi,
  priority: priority,
);

DownloadedLecture _inProgress(
  String lectureId,
  String taskId, {
  bool isAuto = false,
}) => DownloadedLecture(
  lectureId: lectureId,
  title: 'Class $lectureId',
  filePath: '',
  downloadedAt: DateTime(2026),
  taskId: taskId,
  progress: 0.0,
  isAuto: isAuto,
  lastUsedAt: isAuto ? DateTime(2026) : null,
);

DownloadedLecture _finished(
  String lectureId,
  String filePath, {
  bool isAuto = false,
}) => DownloadedLecture(
  lectureId: lectureId,
  title: 'Class $lectureId',
  filePath: filePath,
  downloadedAt: DateTime(2026),
  isAuto: isAuto,
  lastUsedAt: isAuto ? DateTime(2026) : null,
);

void _emit(TaskUpdate update) {
  final downloader = FileDownloader().downloaderForTesting;
  if (update is TaskStatusUpdate) {
    downloader.processStatusUpdate(update);
  } else if (update is TaskProgressUpdate) {
    downloader.processProgressUpdate(update);
  }
}

/// Lets in-flight update handling (stream hops, Hive and file IO) finish.
Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

/// Waits until [condition] holds (update handling is asynchronous).
Future<void> _until(bool Function() condition) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('condition not met in time');
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final storage = _MemoryStorage();
  final native = _FakeNative();
  late Directory root;
  late _FakePathProvider paths;
  late DownloadRepository repo;
  late DownloadSettingsRepository settings;
  late DownloadService service;
  String? audioVersion;

  String lecturesDir() => '${root.path}/docs/lectures';
  String appPath(String lectureId) => '${lecturesDir()}/$lectureId.mp3';
  File writeAppFile(String lectureId) =>
      File(appPath(lectureId))..writeAsStringSync('audio');

  setUpAll(() async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    // background_downloader checks connectivity (via connectivity_plus) as
    // it initializes; report Wi-Fi.
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (call) async => call.method == 'check' ? <String>['wifi'] : null,
    );
    // Must be the first FileDownloader() in the isolate.
    FileDownloader(persistentStorage: storage);
    root = await Directory.systemTemp.createTemp('io_download_service_test');
    paths = _FakePathProvider(root);
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.bbflight.background_downloader'),
      native.handle,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      paths.handle,
    );
    Hive.init('${root.path}/hive');
    await initOfflineHive();
    await FileDownloader().ready;
  });

  tearDownAll(() async {
    await Hive.close();
    await root.delete(recursive: true);
  });

  setUp(() async {
    native.reset();
    storage.records.clear();
    storage.paused.clear();
    await downloadsBox.clear();
    await offlineSettingsBox.clear();
    final dir = Directory(lecturesDir());
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    dir.createSync(recursive: true);
    repo = DownloadRepository();
    settings = DownloadSettingsRepository();
    service = createDownloadService(
      downloadRepository: repo,
      settingsRepository: settings,
      audioVersion: () => audioVersion,
    );
    audioVersion = null;
  });

  tearDown(() async {
    await service.dispose();
    // Let database writes from injected updates land before the next test
    // clears the stores.
    await _settle();
  });

  group('download', () {
    test("the user's download saves an in-progress record and enqueues "
        'one task at normal priority, not waiting for Wi-Fi', () async {
      await service.init();
      await service.download(_lecture('l1'), wifiOnly: true);

      final task = native.enqueued.single;
      expect(task.url, 'https://cdn.example.com/l1.mp3');
      expect(task.filename, 'l1.mp3');
      expect(task.baseDirectory, BaseDirectory.applicationDocuments);
      expect(task.directory, 'lectures');
      expect(task.updates, Updates.statusAndProgress);
      expect(task.requiresWiFi, isFalse);
      expect(task.priority, 5);

      final record = repo.get('l1')!;
      expect(record.taskId, task.taskId);
      expect(record.progress, 0.0);
      expect(record.filePath, '');
      expect(record.isAuto, isFalse);
      expect(record.lastUsedAt, isNull);
      expect(record.folderUri, isNull);
    });

    test('an automatic download with wifiOnly waits for Wi-Fi and queues '
        "behind the user's", () async {
      await service.init();
      await service.download(_lecture('l1'), auto: true, wifiOnly: true);

      final task = native.enqueued.single;
      expect(task.requiresWiFi, isTrue);
      expect(task.priority, 8);
      final record = repo.get('l1')!;
      expect(record.taskId, task.taskId);
      expect(record.isAuto, isTrue);
      expect(record.lastUsedAt, isNotNull);
    });

    test(
      'an automatic download without wifiOnly does not wait for Wi-Fi',
      () async {
        await service.init();
        await service.download(_lecture('l1'), auto: true);

        final task = native.enqueued.single;
        expect(task.requiresWiFi, isFalse);
        expect(task.priority, 8);
      },
    );

    test(
      'a lecture without media saves nothing and enqueues nothing',
      () async {
        await service.init();
        await service.download(
          const Lecture(id: 'l1', title: 'Class', durationSeconds: 1),
        );
        expect(repo.get('l1'), isNull);
        expect(native.enqueued, isEmpty);
      },
    );

    test('the downloader refusing the task drops the record', () async {
      native.enqueueResult = false;
      await service.init();
      await service.download(_lecture('l1'));
      expect(repo.get('l1'), isNull);
    });

    test('the downloader throwing on enqueue drops the record', () async {
      native.enqueueResult = Exception('boom');
      await service.init();
      await service.download(_lecture('l1'));
      expect(repo.get('l1'), isNull);
    });
  });

  group('audio versions', () {
    final both = _lecture('l1').copyWith(
      representations: [
        ..._lecture('l1').representations,
        const MediaRepresentation(
          id: 'l1-c',
          url: 'https://cdn.example.com/l1-clean.mp3',
          type: 'audio',
          version: 'clean',
        ),
      ],
    );

    test('downloads the version preferred when it is asked to, and records '
        'which it is', () async {
      await service.init();
      audioVersion = 'clean';
      await service.download(both);
      await service.download(_lecture('l2'));

      expect(native.enqueued.map((t) => t.url), [
        'https://cdn.example.com/l1-clean.mp3',
        'https://cdn.example.com/l2.mp3',
      ]);
      expect(service.record('l1')!.audioVersion, 'clean');
      // It has no such version: the original.
      expect(service.record('l2')!.audioVersion, isNull);
    });

    test("the user's download over an automatic one in another version "
        'replaces its file', () async {
      final file = writeAppFile('l1');
      await repo.save(_finished('l1', file.path, isAuto: true));
      await service.init();
      audioVersion = 'clean';
      await service.download(both);

      expect(file.existsSync(), isFalse);
      expect(
        native.enqueued.single.url,
        'https://cdn.example.com/l1-clean.mp3',
      );
      final record = repo.get('l1')!;
      expect(record.isAuto, isFalse);
      expect(record.audioVersion, 'clean');
      expect(record.taskId, native.enqueued.single.taskId);
    });

    test("the user's finished download is left as saved", () async {
      final file = writeAppFile('l1');
      await repo.save(_finished('l1', file.path));
      await service.init();
      audioVersion = 'clean';
      await service.download(both);
      expect(file.existsSync(), isTrue);
      expect(native.enqueued, isEmpty);
    });
  });

  group('task updates', () {
    test('a progress update stores the progress', () async {
      final task = _task('l1');
      native.queued.add(task);
      await repo.save(_inProgress('l1', task.taskId));
      await service.init();

      _emit(TaskProgressUpdate(task, 0.4));
      await _until(() => repo.get('l1')?.progress == 0.4);
      expect(repo.get('l1')!.taskId, task.taskId);
    });

    test(
      'a complete update stores the file path and clears the task',
      () async {
        final task = _task('l1');
        native.queued.add(task);
        await repo.save(_inProgress('l1', task.taskId));
        await service.init();

        _emit(TaskStatusUpdate(task, TaskStatus.complete));
        await _until(() => repo.get('l1')?.taskId == null);
        final record = repo.get('l1')!;
        expect(record.filePath, appPath('l1'));
        expect(record.progress, isNull);
        expect(record.fileUri, isNull);
      },
    );

    for (final status in [
      TaskStatus.failed,
      TaskStatus.canceled,
      TaskStatus.notFound,
    ]) {
      test('a ${status.name} update deletes the record', () async {
        final task = _task('l1');
        native.queued.add(task);
        await repo.save(_inProgress('l1', task.taskId));
        await service.init();
        expect(repo.get('l1'), isNotNull);

        _emit(TaskStatusUpdate(task, status));
        await _until(() => repo.get('l1') == null);
      });
    }

    test('an update for another task leaves the record alone', () async {
      final task = _task('l1');
      native.queued.add(task);
      await repo.save(_inProgress('l1', task.taskId));
      await service.init();

      _emit(TaskStatusUpdate(_task('l1'), TaskStatus.failed));
      _emit(TaskProgressUpdate(_task('l1'), 0.9));
      await _settle();
      expect(repo.get('l1'), _inProgress('l1', task.taskId));
    });

    test('regression c48c068: a complete update for a task the record no '
        'longer points to leaves the record and the file alone', () async {
      final oldTask = _task('l1');
      final current = _inProgress('l1', 'requeued-task');
      native.queued.add(_task('l1', taskId: 'requeued-task'));
      await repo.save(current);
      final file = writeAppFile('l1');
      await service.init();

      _emit(TaskStatusUpdate(oldTask, TaskStatus.complete));
      await _settle();
      expect(repo.get('l1'), current);
      expect(file.existsSync(), isTrue);
    });

    test('regression c48c068: a record given a new task while the complete '
        'update awaits the file path is not overwritten', () async {
      // The temporary folder's path is held, so filePath() is still
      // pending when the record changes.
      final gate = paths.gates['getTemporaryDirectory'] = Completer<void>();
      final reached = paths.reached['getTemporaryDirectory'] =
          Completer<void>();
      final task = _task('l1', baseDirectory: BaseDirectory.temporary);
      native.queued.add(task);
      await repo.save(_inProgress('l1', task.taskId));
      await service.init();

      _emit(TaskStatusUpdate(task, TaskStatus.complete));
      await reached.future;
      final requeued = _inProgress('l1', 'requeued-task');
      await repo.save(requeued);
      gate.complete();
      await _settle();
      expect(repo.get('l1'), requeued);
    });

    test('regression c48c068: a record removed while the complete update '
        'awaits the file path is not re-created', () async {
      final gate = paths.gates['getApplicationSupportDirectory'] =
          Completer<void>();
      final reached = paths.reached['getApplicationSupportDirectory'] =
          Completer<void>();
      final task = _task('l1', baseDirectory: BaseDirectory.applicationSupport);
      native.queued.add(task);
      await repo.save(_inProgress('l1', task.taskId));
      await service.init();

      _emit(TaskStatusUpdate(task, TaskStatus.complete));
      await reached.future;
      await repo.delete('l1');
      gate.complete();
      await _settle();
      expect(repo.get('l1'), isNull);
    });

    test('a complete update after the record was removed deletes the '
        'orphaned file', () async {
      final task = _task('l1');
      final file = writeAppFile('l1');
      await service.init();

      _emit(TaskStatusUpdate(task, TaskStatus.complete));
      await _until(() => !file.existsSync());
      expect(repo.get('l1'), isNull);
    });

    test('a complete update with no file location drops the record', () async {
      // A picked-folder task whose update carries no file URI.
      final task = UriDownloadTask(
        url: 'https://cdn.example.com/l1.mp3',
        filename: 'l1.mp3',
        directoryUri: Uri.parse('content://tree/primary%3AMusic'),
        updates: Updates.statusAndProgress,
      );
      native.queued.add(task);
      await repo.save(_inProgress('l1', task.taskId));
      await service.init();

      _emit(TaskStatusUpdate(task, TaskStatus.complete));
      await _until(() => repo.get('l1') == null);
    });

    test('a complete picked-folder update stores the file URI', () async {
      // The native side reports the saved file's URI packed into the
      // filename (background_downloader's `:::name::::::uri:::` form).
      final json = UriDownloadTask(
        url: 'https://cdn.example.com/l1.mp3',
        filename: 'l1.mp3',
        directoryUri: Uri.parse('content://tree/primary%3AMusic'),
        updates: Updates.statusAndProgress,
      ).toJson();
      json['filename'] =
          ':::l1.mp3::::::content://tree/primary%3AMusic/l1.mp3:::';
      final task = Task.createFromJson(json) as UriDownloadTask;
      native.queued.add(task);
      expect(task.fileUri, Uri.parse('content://tree/primary%3AMusic/l1.mp3'));
      await repo.save(_inProgress('l1', task.taskId));
      await service.init();

      _emit(TaskStatusUpdate(task, TaskStatus.complete));
      await _until(() => repo.get('l1')?.taskId == null);
      final record = repo.get('l1')!;
      expect(record.fileUri, 'content://tree/primary%3AMusic/l1.mp3');
      expect(record.filePath, '');
    });
  });

  group('init', () {
    test('regression 2cf19da: records left in progress are settled from '
        "the downloader's state", () async {
      // Finished while the app wasn't running: complete in the database.
      final completed = _task('done');
      writeAppFile('done');
      storage.records[completed.taskId] = TaskRecord(
        completed,
        TaskStatus.complete,
        1.0,
        -1,
      );
      // Failed while the app wasn't running.
      final failed = _task('failed');
      storage.records[failed.taskId] = TaskRecord(
        failed,
        TaskStatus.failed,
        -1.0,
        -1,
      );
      // Still queued natively, never recorded.
      final queued = _task('queued');
      native.queued.add(queued);
      // Unknown to the downloader and not queued.
      final unknown = _task('unknown');
      // Its file arrived while the app wasn't running (no final state).
      final arrived = _task('arrived');
      writeAppFile('arrived');
      storage.records[arrived.taskId] = TaskRecord(
        arrived,
        TaskStatus.running,
        0.5,
        -1,
      );
      // Recorded as enqueued but neither queued nor on disk: kept for the
      // downloader's own rescheduling.
      final killed = _task('killed');
      storage.records[killed.taskId] = TaskRecord(
        killed,
        TaskStatus.enqueued,
        0.0,
        -1,
      );
      for (final t in [completed, failed, queued, unknown, arrived, killed]) {
        await repo.save(_inProgress(t.filename.split('.').first, t.taskId));
      }

      await service.init();

      final done = repo.get('done')!;
      expect(done.taskId, isNull);
      expect(done.filePath, appPath('done'));
      expect(repo.get('failed'), isNull);
      expect(repo.get('queued'), _inProgress('queued', queued.taskId));
      expect(repo.get('unknown'), isNull);
      final arrivedRecord = repo.get('arrived')!;
      expect(arrivedRecord.taskId, isNull);
      expect(arrivedRecord.filePath, appPath('arrived'));
      expect(repo.get('killed'), _inProgress('killed', killed.taskId));
    });

    test('finished records are left alone', () async {
      final record = _finished('l1', appPath('l1'));
      writeAppFile('l1');
      await repo.save(record);
      await service.init();
      expect(repo.get('l1'), record);
    });

    test('a stored picked folder with no name (legacy permission) is '
        'cleared', () async {
      await offlineSettingsBox.put(
        'download_location_uri',
        'content://tree/primary%3AMusic',
      );
      await service.init();
      expect(settings.getLocationUri(), isNull);
      expect(settings.getLocationName(), isNull);
    });

    test('a stored picked folder with a name is kept', () async {
      await settings.setLocation(
        'content://tree/primary%3AMusic',
        name: 'Music',
      );
      await service.init();
      expect(settings.getLocationUri(), 'content://tree/primary%3AMusic');
      expect(settings.getLocationName(), 'Music');
    });

    test('download() called before init() finishes waits for it', () async {
      final gate = native.allTasksGate = Completer<void>();
      final init = service.init();
      final download = service.download(_lecture('l1'));
      await _settle();
      expect(native.enqueued, isEmpty);
      expect(repo.get('l1'), isNull);

      gate.complete();
      await init;
      await download;
      expect(native.enqueued, hasLength(1));
      expect(repo.get('l1')!.taskId, native.enqueued.single.taskId);
    });
  });

  group('promotion and touch', () {
    test("the user's download over a finished automatic download only "
        'makes it theirs', () async {
      final auto = _finished('l1', appPath('l1'), isAuto: true);
      await repo.save(auto);
      await service.init();

      await service.download(_lecture('l1'));
      expect(repo.get('l1'), auto.copyWith(isAuto: false));
      expect(native.enqueued, isEmpty);
    });

    test("the user's download over a running automatic download only makes "
        'it theirs', () async {
      final task = _task('l1', requiresWiFi: true, priority: 8);
      storage.records[task.taskId] = TaskRecord(
        task,
        TaskStatus.running,
        0.3,
        -1,
      );
      native.queued.add(task);
      final auto = _inProgress('l1', task.taskId, isAuto: true);
      await repo.save(auto);
      await service.init();

      await service.download(_lecture('l1'));
      expect(repo.get('l1'), auto.copyWith(isAuto: false));
      expect(native.enqueued, isEmpty);
      expect(native.cancelled, isEmpty);
    });

    test("the user's download over a waiting automatic download re-queues "
        "it as the user's", () async {
      final old = _task('l1', requiresWiFi: true, priority: 8);
      storage.records[old.taskId] = TaskRecord(
        old,
        TaskStatus.enqueued,
        0.0,
        -1,
      );
      native.queued.add(old);
      await repo.save(_inProgress('l1', old.taskId, isAuto: true));
      await service.init();

      await service.download(_lecture('l1'));
      final task = native.enqueued.single;
      expect(task.requiresWiFi, isFalse);
      expect(task.priority, 5);
      expect(native.cancelled, [old.taskId]);
      final record = repo.get('l1')!;
      expect(record.isAuto, isFalse);
      expect(record.taskId, task.taskId);
      expect(record.progress, 0.0);

      // The old task's cancellation arrives later: the record stays.
      _emit(TaskStatusUpdate(old, TaskStatus.canceled));
      await _settle();
      expect(repo.get('l1'), record);
    });

    test(
      'an automatic download over an automatic record marks it used',
      () async {
        final auto = _finished('l1', appPath('l1'), isAuto: true);
        await repo.save(auto);
        await service.init();

        await service.download(_lecture('l1'), auto: true);
        final record = repo.get('l1')!;
        expect(record.lastUsedAt!.isAfter(auto.lastUsedAt!), isTrue);
        expect(record.copyWith(lastUsedAt: auto.lastUsedAt), auto);
        expect(native.enqueued, isEmpty);
      },
    );

    test(
      "either kind of download over the user's record does nothing",
      () async {
        final mine = _finished('l1', appPath('l1'));
        await repo.save(mine);
        await service.init();

        await service.download(_lecture('l1'));
        await service.download(_lecture('l1'), auto: true);
        expect(repo.get('l1'), mine);
        expect(native.enqueued, isEmpty);
      },
    );
  });

  group('removeAuto', () {
    test("leaves the user's download alone", () async {
      final task = _task('l1');
      native.queued.add(task);
      final mine = _inProgress('l1', task.taskId);
      await repo.save(mine);
      await service.init();

      await service.removeAuto('l1');
      expect(repo.get('l1'), mine);
      expect(native.cancelled, isEmpty);
    });

    test('cancels an automatic download in progress and drops it', () async {
      final task = _task('l1', priority: 8);
      native.queued.add(task);
      await repo.save(_inProgress('l1', task.taskId, isAuto: true));
      await service.init();

      await service.removeAuto('l1');
      expect(native.cancelled, [task.taskId]);
      expect(repo.get('l1'), isNull);
    });

    test("deletes a finished automatic download's file and record", () async {
      final file = writeAppFile('l1');
      await repo.save(_finished('l1', appPath('l1'), isAuto: true));
      await service.init();

      await service.removeAuto('l1');
      expect(file.existsSync(), isFalse);
      expect(repo.get('l1'), isNull);
    });
  });

  group('requeueWaitingAuto', () {
    test('re-queues only waiting automatic tasks whose Wi-Fi setting '
        'differs', () async {
      final waiting = _task('waiting', requiresWiFi: true, priority: 8);
      final running = _task('running', requiresWiFi: true, priority: 8);
      storage.records[running.taskId] = TaskRecord(
        running,
        TaskStatus.running,
        0.2,
        -1,
      );
      // Unrealistic for the user's own task, but shows the isAuto check.
      final mine = _task('mine', requiresWiFi: true);
      final matching = _task('matching', priority: 8);
      for (final t in [waiting, running, mine, matching]) {
        native.queued.add(t);
        native.known[t.taskId] = t;
      }
      await repo.save(_inProgress('waiting', waiting.taskId, isAuto: true));
      await repo.save(_inProgress('running', running.taskId, isAuto: true));
      await repo.save(_inProgress('mine', mine.taskId));
      await repo.save(_inProgress('matching', matching.taskId, isAuto: true));
      await service.init();

      await service.requeueWaitingAuto(wifiOnly: false);

      final replacement = native.enqueued.single;
      expect(replacement.url, waiting.url);
      expect(replacement.requiresWiFi, isFalse);
      expect(replacement.priority, 8);
      expect(replacement.taskId, isNot(waiting.taskId));
      expect(native.cancelled, [waiting.taskId]);
      final record = repo.get('waiting')!;
      expect(record.taskId, replacement.taskId);
      expect(record.progress, 0.0);
      expect(record.isAuto, isTrue);

      expect(repo.get('running')!.taskId, running.taskId);
      expect(repo.get('mine')!.taskId, mine.taskId);
      expect(repo.get('matching')!.taskId, matching.taskId);

      // The replaced task's cancellation arrives later: the record stays.
      _emit(TaskStatusUpdate(waiting, TaskStatus.canceled));
      await _settle();
      expect(repo.get('waiting'), record);
    });
  });

  group('cancel and delete', () {
    test('cancel() cancels the task and deletes the record', () async {
      final task = _task('l1');
      native.queued.add(task);
      await repo.save(_inProgress('l1', task.taskId));
      await service.init();

      await service.cancel('l1');
      expect(native.cancelled, [task.taskId]);
      expect(repo.get('l1'), isNull);
    });

    test('cancel() leaves a finished download alone', () async {
      final file = writeAppFile('l1');
      final done = _finished('l1', appPath('l1'));
      await repo.save(done);
      await service.init();

      await service.cancel('l1');
      expect(repo.get('l1'), done);
      expect(file.existsSync(), isTrue);
      expect(native.cancelled, isEmpty);
    });

    test('cancel() called before init() finishes waits for it', () async {
      final task = _task('l1');
      native.queued.add(task);
      await repo.save(_inProgress('l1', task.taskId));
      final gate = native.allTasksGate = Completer<void>();
      final init = service.init();
      final cancel = service.cancel('l1');
      await _settle();
      expect(native.cancelled, isEmpty);
      expect(repo.get('l1'), isNotNull);

      gate.complete();
      await init;
      await cancel;
      expect(native.cancelled, [task.taskId]);
      expect(repo.get('l1'), isNull);
    });

    test("delete() removes a finished download's record and file", () async {
      final file = writeAppFile('l1');
      await repo.save(_finished('l1', appPath('l1')));
      await service.init();

      await service.delete('l1');
      expect(repo.get('l1'), isNull);
      expect(file.existsSync(), isFalse);
    });

    test('delete() of a download in progress cancels its task and removes '
        'the record but no file', () async {
      final task = _task('l1');
      native.queued.add(task);
      final file = writeAppFile('l1');
      await repo.save(_inProgress('l1', task.taskId));
      await service.init();

      await service.delete('l1');
      expect(native.cancelled, [task.taskId]);
      expect(repo.get('l1'), isNull);
      expect(file.existsSync(), isTrue);
    });

    test('delete() called before init() finishes waits for it', () async {
      final file = writeAppFile('l1');
      await repo.save(_finished('l1', appPath('l1')));
      final gate = native.allTasksGate = Completer<void>();
      final init = service.init();
      final delete = service.delete('l1');
      await _settle();
      expect(repo.get('l1'), isNotNull);
      expect(file.existsSync(), isTrue);

      gate.complete();
      await init;
      await delete;
      expect(repo.get('l1'), isNull);
      expect(file.existsSync(), isFalse);
    });
  });

  group('localUri', () {
    test('is null for a download in progress', () async {
      final task = _task('l1');
      native.queued.add(task);
      await repo.save(_inProgress('l1', task.taskId));
      await service.init();

      expect(await service.localUri('l1'), isNull);
      expect(repo.get('l1'), isNotNull);
    });

    test('is null with no record', () async {
      await service.init();
      expect(await service.localUri('l1'), isNull);
    });

    test('is a file URI for a finished file that exists', () async {
      writeAppFile('l1');
      await repo.save(_finished('l1', appPath('l1')));
      await service.init();

      expect(await service.localUri('l1'), Uri.file(appPath('l1')));
    });

    test('regression b11ddbc: a finished file deleted outside the app is '
        'null and drops the record', () async {
      await repo.save(_finished('l1', appPath('l1')));
      await service.init();

      expect(await service.localUri('l1'), isNull);
      expect(repo.get('l1'), isNull);
    });

    test('regression b11ddbc: a record changed while the file is checked '
        'is not dropped', () async {
      await repo.save(_finished('l1', appPath('l1')));
      await service.init();

      final uri = service.localUri('l1');
      // Runs before the file check completes (Hive applies it at once).
      final changed = _finished('l1', appPath('l1')).copyWith(title: 'New');
      unawaited(repo.save(changed));
      expect(await uri, isNull);
      expect(repo.get('l1'), changed);
    });

    test('a stale absolute path (iOS moved the app folder) whose file is '
        'in app documents returns the moved path and stores it', () async {
      writeAppFile('l1');
      final stale = '${root.path}/old-container/Documents/lectures/l1.mp3';
      await repo.save(_finished('l1', stale));
      await service.init();

      expect(await service.localUri('l1'), Uri.file(appPath('l1')));
      expect(repo.get('l1')!.filePath, appPath('l1'));
    });

    test('a picked-folder file:// URI that exists is returned', () async {
      final file = writeAppFile('picked');
      await repo.save(
        _finished('l1', '').copyWith(fileUri: file.uri.toString()),
      );
      await service.init();

      expect(await service.localUri('l1'), file.uri);
    });

    test('a picked-folder file:// URI whose file is gone is null and drops '
        'the record', () async {
      await repo.save(
        _finished(
          'l1',
          '',
        ).copyWith(fileUri: Uri.file('${root.path}/gone.mp3').toString()),
      );
      await service.init();

      expect(await service.localUri('l1'), isNull);
      expect(repo.get('l1'), isNull);
    });

    test('a content:// URI is returned unchecked', () async {
      await repo.save(
        _finished(
          'l1',
          '',
        ).copyWith(fileUri: 'content://tree/primary%3AMusic/l1.mp3'),
      );
      await service.init();

      expect(
        await service.localUri('l1'),
        Uri.parse('content://tree/primary%3AMusic/l1.mp3'),
      );
      expect(repo.get('l1'), isNotNull);
    });
  });

  group('fileSize', () {
    test("is a finished app-storage file's length", () async {
      writeAppFile('l1'); // 'audio': 5 bytes
      await repo.save(_finished('l1', appPath('l1')));
      await service.init();
      expect(await service.fileSize('l1'), 5);
    });

    test('follows a stale path to the moved file', () async {
      writeAppFile('l1');
      final stale = '${root.path}/old-container/Documents/lectures/l1.mp3';
      await repo.save(_finished('l1', stale));
      await service.init();
      expect(await service.fileSize('l1'), 5);
    });

    test('is null with no record, in progress, file gone, or a picked '
        'folder', () async {
      final task = _task('l2');
      native.queued.add(task);
      await repo.save(_inProgress('l2', task.taskId));
      await repo.save(_finished('l3', appPath('l3')));
      final picked = writeAppFile('picked');
      await repo.save(
        _finished('l4', '').copyWith(fileUri: picked.uri.toString()),
      );
      await service.init();
      expect(await service.fileSize('l1'), isNull);
      expect(await service.fileSize('l2'), isNull);
      expect(await service.fileSize('l3'), isNull);
      expect(await service.fileSize('l4'), isNull);
    });
  });

  group('clearLocation', () {
    test('goes back to app storage', () async {
      await settings.setLocation('content://tree/Music', name: 'Music');
      await service.init();
      await service.clearLocation();
      expect(settings.getLocationUri(), isNull);
      expect(settings.getLocationName(), isNull);
    });
  });

  group('forgetUnplayable', () {
    test('an app-storage download loses its record and its file', () async {
      final file = writeAppFile('l1');
      await repo.save(_finished('l1', appPath('l1')));
      await service.init();

      await service.forgetUnplayable('l1');
      expect(repo.get('l1'), isNull);
      expect(file.existsSync(), isFalse);
    });

    test(
      'a picked-folder download loses its record but keeps its file',
      () async {
        final file = writeAppFile('picked');
        await repo.save(
          _finished('l1', '').copyWith(fileUri: file.uri.toString()),
        );
        await service.init();

        await service.forgetUnplayable('l1');
        expect(repo.get('l1'), isNull);
        expect(file.existsSync(), isTrue);
      },
    );

    test('a download in progress is left alone', () async {
      final task = _task('l1');
      native.queued.add(task);
      final record = _inProgress('l1', task.taskId);
      await repo.save(record);
      await service.init();

      await service.forgetUnplayable('l1');
      expect(repo.get('l1'), record);
      expect(native.cancelled, isEmpty);
    });
  });
}
