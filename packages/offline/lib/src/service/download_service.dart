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
  String? localPath(String lectureId);
}
