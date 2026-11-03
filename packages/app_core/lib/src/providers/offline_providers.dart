import 'package:offline/offline.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'offline_providers.g.dart';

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
