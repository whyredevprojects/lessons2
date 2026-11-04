import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:offline/offline.dart';

DownloadedLecture _record(String id, {String filePath = ''}) =>
    DownloadedLecture(
      lectureId: id,
      title: 'Class $id',
      filePath: filePath,
      downloadedAt: DateTime(2026),
    );

/// Collects a stream's events so a test can wait for the nth one.
class _Recorder<T> {
  _Recorder(Stream<T> stream) {
    _sub = stream.listen(events.add);
  }

  final events = <T>[];
  late final StreamSubscription<T> _sub;

  Future<void> waitFor(int count) async {
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (events.length < count) {
      if (DateTime.now().isAfter(deadline)) {
        fail('expected $count events, got ${events.length}: $events');
      }
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  /// Waits for the first event and lets the stream subscribe to the box's
  /// changes (see the skipped race test below).
  Future<void> started() async {
    await waitFor(1);
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }

  /// Waits for an event equal to [expected].
  Future<void> waitForValue(T expected) async {
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (events.isEmpty || events.last != expected) {
      if (DateTime.now().isAfter(deadline)) {
        fail('expected $expected, got $events');
      }
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  Future<void> cancel() => _sub.cancel();
}

void main() {
  late Directory tmpDir;
  final repo = DownloadRepository();
  final settings = DownloadSettingsRepository();

  setUp(() async {
    tmpDir = await Directory.systemTemp.createTemp('download_repositories');
    Hive.init(tmpDir.path);
    await initOfflineHive();
  });

  tearDown(() async {
    await Hive.close();
    await tmpDir.delete(recursive: true);
  });

  group('DownloadRepository', () {
    test(
      'stores records in the offline_downloads box keyed by lecture id',
      () async {
        await repo.save(_record('l1'));
        expect(
          Hive.box<DownloadedLecture>('offline_downloads').get('l1'),
          _record('l1'),
        );
        expect(repo.get('l1'), _record('l1'));
        expect(repo.getAll(), [_record('l1')]);
        await repo.delete('l1');
        expect(repo.get('l1'), isNull);
      },
    );

    test('watch(id) emits the current record, then each save and null after '
        'delete; other ids do not emit', () async {
      await repo.save(_record('l1'));
      final watched = _Recorder(repo.watch('l1'));
      await watched.started();
      expect(watched.events, [_record('l1')]);

      final updated = _record('l1', filePath: '/l1.mp3');
      await repo.save(updated);
      await watched.waitFor(2);
      await repo.save(_record('other'));
      await repo.delete('other');
      await repo.delete('l1');
      await watched.waitFor(3);
      // Give a stray event for 'other' time to arrive.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(watched.events, [_record('l1'), updated, null]);
      await watched.cancel();
    });

    test('watch(id) starts with null when there is no record', () async {
      final watched = _Recorder(repo.watch('l1'));
      await watched.waitFor(1);
      expect(watched.events, [null]);
      await watched.cancel();
    });

    test(
      'watchAll emits the current list, then the list after each change',
      () async {
        await repo.save(_record('l1'));
        final watched = _Recorder(repo.watchAll());
        await watched.started();
        expect(watched.events.single, [_record('l1')]);

        await repo.save(_record('l2'));
        await watched.waitFor(2);
        expect(watched.events[1].map((d) => d.lectureId).toSet(), {'l1', 'l2'});
        await repo.delete('l1');
        await watched.waitFor(3);
        expect(watched.events[2], [_record('l2')]);
        await watched.cancel();
      },
    );
  });

  group('DownloadRepository race', () {
    test(
      'watch(id) reports a change made as soon as the first event arrives',
      () async {
        final first = Completer<void>();
        final events = <DownloadedLecture?>[];
        final sub = repo.watch('l1').listen((e) {
          events.add(e);
          if (!first.isCompleted) first.complete();
        });
        await first.future;
        await repo.save(_record('l1'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(events, [null, _record('l1')]);
        await sub.cancel();
      },
    );

    test(
      'watchAll reports a change made as soon as the first event arrives',
      () async {
        final first = Completer<void>();
        final events = <List<DownloadedLecture>>[];
        final sub = repo.watchAll().listen((e) {
          events.add(e);
          if (!first.isCompleted) first.complete();
        });
        await first.future;
        await repo.save(_record('l1'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(events, [
          <DownloadedLecture>[],
          [_record('l1')],
        ]);
        await sub.cancel();
      },
    );
  });

  group('DownloadSettingsRepository', () {
    test('is app storage (null) until a folder is picked', () {
      expect(settings.getLocationUri(), isNull);
      expect(settings.getLocationName(), isNull);
    });

    test(
      'setLocation stores the URI and name under their persisted keys',
      () async {
        await settings.setLocation('content://tree/Music', name: 'Music');
        expect(settings.getLocationUri(), 'content://tree/Music');
        expect(settings.getLocationName(), 'Music');
        // Persisted user data: the box and key names must not change.
        final box = Hive.box<String>('offline_settings');
        expect(box.get('download_location_uri'), 'content://tree/Music');
        expect(box.get('download_location_name'), 'Music');
      },
    );

    test('watch emits the current location, then each change', () async {
      final watched = _Recorder(settings.watch());
      await watched.waitFor(1);
      expect(watched.events.single, (uri: null, name: null));
      await settings.setLocation('content://tree/Music', name: 'Music');
      await watched.waitForValue((uri: 'content://tree/Music', name: 'Music'));
      await settings.clearLocation();
      await watched.waitForValue((uri: null, name: null));
      await watched.cancel();
    });

    test('watch reports a change made as soon as the first event arrives '
        '(it listens to the box before reading)', () async {
      final first = Completer<void>();
      final events = <DownloadLocation>[];
      final sub = settings.watch().listen((e) {
        events.add(e);
        if (!first.isCompleted) first.complete();
      });
      await first.future;
      await settings.setLocation('content://tree/Music', name: 'Music');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(events.first, (uri: null, name: null));
      expect(events.last, (uri: 'content://tree/Music', name: 'Music'));
      await sub.cancel();
    });

    test('watch never emits a half-written location', () async {
      await settings.setLocation('content://tree/A', name: 'A');
      final events = <DownloadLocation>[];
      final sub = settings.watch().listen(events.add);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await settings.setLocation('content://tree/B', name: 'B');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await settings.clearLocation();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(events, [
        (uri: 'content://tree/A', name: 'A'),
        (uri: 'content://tree/B', name: 'B'),
        (uri: null, name: null),
      ]);
      await sub.cancel();
    });

    test('watch ignores other keys in the settings box', () async {
      final events = <DownloadLocation>[];
      final sub = settings.watch().listen(events.add);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await offlineSettingsBox.put('something_else', 'x');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(events, [(uri: null, name: null)]);
      await sub.cancel();
    });

    test('clearLocation removes both', () async {
      await settings.setLocation('content://tree/Music', name: 'Music');
      await settings.clearLocation();
      expect(settings.getLocationUri(), isNull);
      expect(settings.getLocationName(), isNull);
    });
  });
}
