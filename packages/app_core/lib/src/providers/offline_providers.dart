import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline/offline.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'offline_providers.g.dart';

/// Whether this platform manages downloads in the app. False on web, where
/// a download is a browser download the app can't track: every download
/// control and the Downloads page are hidden there. Pages must not watch
/// the other download providers when it is false.
@Riverpod(keepAlive: true)
bool downloadsSupported(Ref ref) => !kIsWeb;

@Riverpod(keepAlive: true)
DownloadRepository downloadRepository(Ref ref) => DownloadRepository();

@Riverpod(keepAlive: true)
DownloadSettingsRepository downloadSettingsRepository(Ref ref) =>
    DownloadSettingsRepository();

@Riverpod(keepAlive: true)
DownloadService downloadService(Ref ref) {
  final service = createDownloadService(
    downloadRepository: ref.watch(downloadRepositoryProvider),
    settingsRepository: ref.watch(downloadSettingsRepositoryProvider),
  );
  service.init();
  ref.onDispose(service.dispose);
  return service;
}

@riverpod
Stream<DownloadedLecture?> lectureDownload(Ref ref, String lectureId) =>
    ref.watch(downloadRepositoryProvider).watch(lectureId);

@riverpod
Stream<List<DownloadedLecture>> allDownloads(Ref ref) =>
    ref.watch(downloadRepositoryProvider).watchAll();

/// Every download record (finished or in progress) by lecture id: the one
/// place lists and bulk actions read download state from. Widgets `select`
/// their own id from it. Empty while loading, on error and where downloads
/// are not supported.
@riverpod
Map<String, DownloadedLecture> downloadIndex(Ref ref) {
  if (!ref.watch(downloadsSupportedProvider)) return const {};
  final all = ref.watch(allDownloadsProvider).value ?? const [];
  return {for (final d in all) d.lectureId: d};
}

/// How many downloads are queued or running (the Downloads badge).
@riverpod
int activeDownloadCount(Ref ref) => ref.watch(
  downloadIndexProvider.select(
    (index) => index.values.where((d) => d.isInProgress).length,
  ),
);

extension DownloadedLectureState on DownloadedLecture {
  /// Queued or running: the record has a task and no finished file yet.
  bool get isInProgress => taskId != null;

  /// Finished: the file is on the device.
  bool get isFinished => taskId == null;
}
