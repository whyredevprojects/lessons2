import 'package:data_models/data_models.dart';
import '../models/downloaded_lecture.dart';
import '../repository/download_repository.dart';
import 'download_request.dart';
import '../repository/download_settings_repository.dart';

abstract class DownloadService {
  DownloadRepository get downloadRepository;
  DownloadSettingsRepository get settingsRepository;
  Future<void> init();
  Future<void> dispose();

  /// Downloads [lecture]; see [downloadActionFor] for what happens when it
  /// already has a record. [auto] marks an automatic download: always saved
  /// in app storage (never a picked folder), behind the user's downloads,
  /// and waiting for Wi-Fi when [wifiOnly].
  Future<void> download(
    Lecture lecture, {
    bool auto = false,
    bool wifiOnly = false,
  });
  Future<void> cancel(String lectureId);
  Future<void> delete(String lectureId);

  /// Every download record (the user's and automatic), read now.
  List<DownloadedLecture> currentRecords();

  /// Removes [lectureId]'s download only if it is still automatic: cancels
  /// it if in progress, deletes its file if finished. Checks and removes
  /// the record before anything waits, so a download the user just made
  /// theirs is never removed.
  Future<void> removeAuto(String lectureId);

  /// Re-queues automatic downloads still waiting to start so they follow
  /// [wifiOnly] (turning Wi-Fi only off shouldn't leave them waiting).
  Future<void> requeueWaitingAuto({required bool wifiOnly});

  /// Where [lectureId]'s finished download can be played from (a file in
  /// app storage, or a file in a folder the user picked), or null when it
  /// isn't downloaded or its file is gone.
  Future<Uri?> localUri(String lectureId);

  /// Forgets [lectureId]'s finished download after its file failed to play,
  /// so the class streams and shows as not downloaded. A file in app
  /// storage is deleted (it is the app's, and broken); one in a folder the
  /// user picked is left alone (it is theirs, and may just be unreachable).
  Future<void> forgetUnplayable(String lectureId);

  /// Whether the user can pick the folder new downloads are saved to.
  bool get supportsCustomLocation;

  /// Lets the user pick the folder new downloads are saved to and stores
  /// it. Returns false when they cancel or it can't be used.
  Future<bool> pickLocation();
}
