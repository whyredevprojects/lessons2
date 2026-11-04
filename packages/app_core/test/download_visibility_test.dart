import 'dart:async';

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

  _edgeTests();
}

/// Feeds [watch] from a controller per id; no Hive box.
class _Repository extends DownloadRepository {
  final controllers = <String, StreamController<DownloadedLecture?>>{};

  StreamController<DownloadedLecture?> of(String id) =>
      controllers.putIfAbsent(id, StreamController<DownloadedLecture?>.new);

  @override
  Stream<DownloadedLecture?> watch(String lectureId) => of(lectureId).stream;
}

void _edgeTests() {
  test('where downloads are not supported, the index, the automatic '
      'records and the badge are empty', () async {
    final fake = FakeDownloadService(
      initial: [
        _rec('mine', auto: false),
        _rec('going', auto: false, done: false),
        _rec('auto', auto: true),
      ],
    );
    final c = ProviderContainer(
      overrides: [
        downloadsSupportedProvider.overrideWithValue(false),
        allDownloadsProvider.overrideWith((ref) => fake.watchAll()),
      ],
    );
    addTearDown(c.dispose);
    c.listen(allDownloadsProvider, (_, __) {});
    c.listen(downloadIndexProvider, (_, __) {});
    c.listen(autoDownloadRecordsProvider, (_, __) {});
    c.listen(activeDownloadCountProvider, (_, __) {});
    await pumpEventQueue();
    expect(c.read(allDownloadsProvider).value, hasLength(3));
    expect(c.read(downloadIndexProvider), isEmpty);
    expect(c.read(autoDownloadRecordsProvider), isEmpty);
    expect(c.read(activeDownloadCountProvider), 0);
  });

  test('lectureDownload hides an automatic record until it is made the '
      "user's", () async {
    final repo = _Repository();
    final c = ProviderContainer(
      overrides: [downloadRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(c.dispose);
    final values = <DownloadedLecture?>[];
    c.listen(
      lectureDownloadProvider('x'),
      (_, next) => next.whenData(values.add),
    );
    final auto = _rec('x', auto: true);
    repo.of('x').add(auto);
    await pumpEventQueue();
    expect(c.read(lectureDownloadProvider('x')).value, isNull);
    expect(c.read(lectureDownloadProvider('x')).hasValue, isTrue);

    final mine = auto.copyWith(isAuto: false);
    repo.of('x').add(mine);
    await pumpEventQueue();
    expect(c.read(lectureDownloadProvider('x')).value, mine);

    repo.of('x').add(null);
    await pumpEventQueue();
    expect(c.read(lectureDownloadProvider('x')).value, isNull);
    expect(values, [null, mine, null]);
  });

  test("lectureDownload shows the user's own record as is", () async {
    final repo = _Repository();
    final c = ProviderContainer(
      overrides: [downloadRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(c.dispose);
    c.listen(lectureDownloadProvider('y'), (_, __) {});
    final mine = _rec('y', auto: false, done: false);
    repo.of('y').add(mine);
    await pumpEventQueue();
    expect(c.read(lectureDownloadProvider('y')).value, mine);
  });

  test('a failing download stream leaves the index empty and the Downloads '
      'page in error', () async {
    final c = ProviderContainer(
      overrides: [
        downloadsSupportedProvider.overrideWithValue(true),
        allDownloadsProvider.overrideWith(
          (ref) => Stream.error(StateError('box failed')),
        ),
      ],
    );
    addTearDown(c.dispose);
    c.listen(downloadIndexProvider, (_, __) {});
    c.listen(visibleDownloadsProvider, (_, __) {});
    c.listen(autoDownloadRecordsProvider, (_, __) {});
    await pumpEventQueue();
    expect(c.read(downloadIndexProvider), isEmpty);
    expect(c.read(autoDownloadRecordsProvider), isEmpty);
    expect(c.read(activeDownloadCountProvider), 0);
    expect(c.read(visibleDownloadsProvider), isA<AsyncError<Object?>>());
  });
}
