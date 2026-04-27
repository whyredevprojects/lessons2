import '../repository/download_repository.dart';
import '../repository/download_settings_repository.dart';
import 'download_service.dart';
import 'download_service_web.dart'
    if (dart.library.io) 'download_service_io.dart'
    as impl;

DownloadService createDownloadService({
  required DownloadRepository downloadRepository,
  required DownloadSettingsRepository settingsRepository,
}) => impl.createDownloadService(
  downloadRepository: downloadRepository,
  settingsRepository: settingsRepository,
);
