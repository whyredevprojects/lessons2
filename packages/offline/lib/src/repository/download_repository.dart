import 'dart:async';

import '../models/downloaded_lecture.dart';
import '../storage/offline_hive.dart';

class DownloadRepository {
  DownloadedLecture? get(String lectureId) => downloadsBox.get(lectureId);

  List<DownloadedLecture> getAll() => downloadsBox.values.toList();

  Future<void> save(DownloadedLecture entry) =>
      downloadsBox.put(entry.lectureId, entry);

  Future<void> delete(String lectureId) => downloadsBox.delete(lectureId);

  /// [lectureId]'s record now, then again whenever it changes.
  Stream<DownloadedLecture?> watch(String lectureId) =>
      _watch(downloadsBox.watch(key: lectureId), () => get(lectureId));

  /// Every record now, then again whenever any changes.
  Stream<List<DownloadedLecture>> watchAll() =>
      _watch(downloadsBox.watch(), getAll);

  /// [read] now, then again on every [events] event. Subscribes to the box
  /// before reading the current value, so a change made right after
  /// listening is never missed.
  Stream<T> _watch<T>(Stream<Object?> events, T Function() read) {
    late StreamController<T> controller;
    StreamSubscription<Object?>? sub;
    controller = StreamController<T>(
      onListen: () {
        sub = events.listen(
          (_) => controller.add(read()),
          onError: controller.addError,
        );
        controller.add(read());
      },
      onPause: () => sub?.pause(),
      onResume: () => sub?.resume(),
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }
}
