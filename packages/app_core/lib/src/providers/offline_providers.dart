import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline/offline.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'audio_version_providers.dart';

// Shells reach downloads through app_core alone, never `offline` itself.
export 'package:offline/offline.dart'
    show
        DownloadLocation,
        DownloadService,
        DownloadedLecture,
        DownloadedLectureState;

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
    // Read at each download: a change must not make a new service.
    audioVersion: () => ref.read(preferredAudioVersionProvider),
  );
  service.init();
  ref.onDispose(service.dispose);
  return service;
}

/// Where new downloads are saved, kept current: the picked folder, or both
/// null for app storage (always, where downloads are not supported or the
/// service offers no custom location). Read and changed only through here
/// and [DownloadService.pickLocation] / [DownloadService.clearLocation].
@Riverpod(keepAlive: true)
Stream<DownloadLocation> downloadLocation(Ref ref) {
  if (!ref.watch(downloadsSupportedProvider) ||
      !ref.watch(downloadServiceProvider).supportsCustomLocation) {
    return Stream.value((uri: null, name: null));
  }
  return ref.watch(downloadSettingsRepositoryProvider).watch();
}

/// The size in bytes of [lectureId]'s finished download, or null when it
/// can't be measured (see [DownloadService.fileSize]).
@riverpod
Future<int?> downloadFileSize(Ref ref, String lectureId) =>
    ref.watch(downloadServiceProvider).fileSize(lectureId);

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
