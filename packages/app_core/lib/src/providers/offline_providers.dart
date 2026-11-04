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

/// [lectureId]'s download as the user sees it: null for an automatic one.
@riverpod
Stream<DownloadedLecture?> lectureDownload(Ref ref, String lectureId) => ref
    .watch(downloadRepositoryProvider)
    .watch(lectureId)
    .map((d) => d != null && d.isAuto ? null : d);

/// **Raw**: every record, automatic downloads included. The UI reads
/// [visibleDownloadsProvider] / [downloadIndexProvider] instead, so
/// automatic downloads never show. Tests feed download state by overriding
/// this one.
@riverpod
Stream<List<DownloadedLecture>> allDownloads(Ref ref) =>
    ref.watch(downloadRepositoryProvider).watchAll();

/// The user's downloads (finished or in progress), without automatic ones:
/// what the Downloads page lists.
@riverpod
AsyncValue<List<DownloadedLecture>> visibleDownloads(Ref ref) => ref
    .watch(allDownloadsProvider)
    .whenData(
      (all) => [
        for (final d in all)
          if (!d.isAuto) d,
      ],
    );

/// The automatic downloads (finished or in progress): for the automatic
/// downloads settings (their count, removing them). Empty where downloads
/// are not supported.
@riverpod
List<DownloadedLecture> autoDownloadRecords(Ref ref) {
  if (!ref.watch(downloadsSupportedProvider)) return const [];
  final all = ref.watch(allDownloadsProvider).value ?? const [];
  return [
    for (final d in all)
      if (d.isAuto) d,
  ];
}

/// The user's download records (finished or in progress) by lecture id: the
/// one place lists and bulk actions read download state from. Widgets
/// `select` their own id from it. Automatic downloads are left out, so a
/// class with one shows as not downloaded and its Download makes it the
/// user's. Empty while loading, on error and where downloads are not
/// supported.
@riverpod
Map<String, DownloadedLecture> downloadIndex(Ref ref) {
  if (!ref.watch(downloadsSupportedProvider)) return const {};
  final all = ref.watch(allDownloadsProvider).value ?? const [];
  return {
    for (final d in all)
      if (!d.isAuto) d.lectureId: d,
  };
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
