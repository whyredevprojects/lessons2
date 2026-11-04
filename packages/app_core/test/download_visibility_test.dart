import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline/offline.dart';

DownloadedLecture _rec(String id, {required bool auto, bool done = true}) =>
    DownloadedLecture(
      lectureId: id,
      title: id,
      filePath: done ? '/$id' : '',
      downloadedAt: DateTime(2026),
      taskId: done ? null : 'task-$id',
      isAuto: auto,
    );

const _lecture = Lecture(
  id: 'auto1',
  title: 'auto1',
  durationSeconds: 60,
  representations: [MediaRepresentation(id: 'r', url: 'u', type: 'audio')],
);

void main() {
  late FakeDownloadService fake;
  late ProviderContainer container;

  setUp(() async {
    fake = FakeDownloadService(
      initial: [
        _rec('mine', auto: false),
        _rec('mineGoing', auto: false, done: false),
        _rec('auto1', auto: true),
        _rec('autoGoing', auto: true, done: false),
      ],
    );
    container = ProviderContainer(
      overrides: [
        downloadsSupportedProvider.overrideWithValue(true),
        downloadServiceProvider.overrideWithValue(fake),
        allDownloadsProvider.overrideWith((ref) => fake.watchAll()),
      ],
    );
    container.listen(downloadIndexProvider, (_, __) {});
    container.listen(autoDownloadRecordsProvider, (_, __) {});
    container.listen(activeDownloadCountProvider, (_, __) {});
    await pumpEventQueue();
  });

  tearDown(() => container.dispose());

  test('the UI sees only the user\'s downloads', () {
    expect(container.read(downloadIndexProvider).keys.toSet(), {
      'mine',
      'mineGoing',
    });
    expect(
      container.read(visibleDownloadsProvider).value!.map((d) => d.lectureId),
      unorderedEquals(['mine', 'mineGoing']),
    );
    expect(container.read(activeDownloadCountProvider), 1);
  });

  test('automatic downloads are listed for their own settings', () {
    expect(
      container.read(autoDownloadRecordsProvider).map((d) => d.lectureId),
      unorderedEquals(['auto1', 'autoGoing']),
    );
  });

  test('a class downloaded automatically is offered for download, and '
      'downloading it makes it the user\'s at once', () async {
    final summary = summarizeDownloads([
      (id: 'auto1', durationSeconds: 60),
      (id: 'mine', durationSeconds: 60),
    ], container.read(downloadIndexProvider));
    expect(summary.toDownload, ['auto1']);
    expect(summary.downloaded, 1);

    await fake.download(_lecture);
    await pumpEventQueue();
    final index = container.read(downloadIndexProvider);
    expect(index['auto1']?.isFinished, isTrue);
    expect(index['auto1']?.isAuto, isFalse);
    expect(
      container.read(autoDownloadRecordsProvider).map((d) => d.lectureId),
      ['autoGoing'],
    );
  });

  test('bulk cancel and remove never touch automatic downloads', () async {
    final index = container.read(downloadIndexProvider);
    await cancelDownloads(fake, ['autoGoing', 'mineGoing'], index);
    await removeDownloads(fake, ['auto1', 'mine'], index);
    expect(fake.cancelled, ['mineGoing']);
    expect(fake.deleted, ['mine']);
  });
}
