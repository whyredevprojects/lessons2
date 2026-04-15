import '../models/downloaded_lecture.dart';
import '../storage/offline_hive.dart';

class DownloadRepository {
  DownloadedLecture? get(String lectureId) => downloadsBox.get(lectureId);

  List<DownloadedLecture> getAll() => downloadsBox.values.toList();

  Future<void> save(DownloadedLecture entry) =>
      downloadsBox.put(entry.lectureId, entry);

  Future<void> delete(String lectureId) => downloadsBox.delete(lectureId);

  Stream<DownloadedLecture?> watch(String lectureId) async* {
    yield get(lectureId);
    yield* downloadsBox.watch(key: lectureId).map((_) => get(lectureId));
  }

  Stream<List<DownloadedLecture>> watchAll() async* {
    yield getAll();
    yield* downloadsBox.watch().map((_) => getAll());
  }
}
