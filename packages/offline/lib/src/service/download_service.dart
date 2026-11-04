import 'package:data_models/data_models.dart';
import '../repository/download_repository.dart';
import '../repository/download_settings_repository.dart';

abstract class DownloadService {
  DownloadRepository get downloadRepository;
  DownloadSettingsRepository get settingsRepository;
  Future<void> init();
  Future<void> dispose();
  Future<void> download(Lecture lecture);
  Future<void> cancel(String lectureId);
  Future<void> delete(String lectureId);

  /// Where [lectureId]'s finished download can be played from (a file in
  /// app storage, or a file in a folder the user picked), or null when it
  /// isn't downloaded or its file is gone.
  Future<Uri?> localUri(String lectureId);

  /// Whether the user can pick the folder new downloads are saved to.
  bool get supportsCustomLocation;

  /// Lets the user pick the folder new downloads are saved to and stores
  /// it. Returns false when they cancel or it can't be used.
  Future<bool> pickLocation();
}
