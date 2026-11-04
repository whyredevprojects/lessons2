import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline/offline.dart';

Lecture _lecture(String id, {bool media = true}) => Lecture(
  id: id,
  title: 'Class $id',
  durationSeconds: 600,
  representations: [
    if (media) MediaRepresentation(id: '${id}_a', url: 'u/$id', type: 'audio'),
  ],
);

DownloadedLecture _record(String id, {bool done = true}) => DownloadedLecture(
  lectureId: id,
  title: id,
  filePath: done ? '/$id' : '',
  downloadedAt: DateTime(2026),
  taskId: done ? null : 't$id',
);

void main() {
  group('summarizeDownloads', () {
    final items = downloadItemsOf([
      _lecture('a'),
      _lecture('b'),
      _lecture('c'),
      _lecture('d'),
    ]);

    test('none downloaded: everything to download, in order', () {
      final s = summarizeDownloads(items, const {});
      expect(s.total, 4);
      expect(s.downloaded, 0);
      expect(s.downloading, 0);
      expect(s.toDownload, ['a', 'b', 'c', 'd']);
      expect(s.remainingSeconds, 2400);
      expect(s.hasAny, isFalse);
      expect(s.allDownloaded, isFalse);
    });

    test('some finished, some in progress', () {
      final s = summarizeDownloads(items, {
        'a': _record('a'),
        'c': _record('c', done: false),
      });
      expect(s.downloaded, 1);
      expect(s.downloading, 1);
      expect(s.isDownloading, isTrue);
      expect(s.toDownload, ['b', 'd']);
      expect(s.remainingSeconds, 1200);
    });

    test('all finished', () {
      final s = summarizeDownloads(items, {
        for (final id in ['a', 'b', 'c', 'd']) id: _record(id),
      });
      expect(s.allDownloaded, isTrue);
      expect(s.toDownload, isEmpty);
    });

    test('an empty group is never "all downloaded"', () {
      expect(summarizeDownloads(const [], const {}).allDownloaded, isFalse);
    });
  });

  group('queueDownloads', () {
    test('queues each loadable class with media, in order', () async {
      final service = FakeDownloadService();
      final lectures = {
        'a': _lecture('a'),
        'b': _lecture('b', media: false),
        'd': _lecture('d'),
      };
      final queued = await queueDownloads(service, ['a', 'b', 'c', 'd'], (
        id,
      ) async {
        if (id == 'c') throw StateError('gone');
        return lectures[id];
      });
      expect(queued, 2);
      expect(service.downloaded, ['a', 'd']);
    });
  });

  group('cancel and remove', () {
    test('cancel touches only downloads in progress', () async {
      final service = FakeDownloadService();
      await cancelDownloads(
        service,
        ['a', 'b', 'c'],
        {'a': _record('a'), 'b': _record('b', done: false)},
      );
      expect(service.cancelled, ['b']);
      expect(service.deleted, isEmpty);
    });

    test('remove deletes every download, finished or in progress', () async {
      final service = FakeDownloadService();
      await removeDownloads(
        service,
        ['a', 'b', 'c'],
        {'a': _record('a'), 'b': _record('b', done: false)},
      );
      expect(service.deleted, ['a', 'b']);
      expect(service.cancelled, isEmpty);
    });
  });
}
