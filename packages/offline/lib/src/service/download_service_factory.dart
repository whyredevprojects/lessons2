import '../repository/download_repository.dart';
import '../repository/download_settings_repository.dart';
import 'download_service.dart';
import 'download_service_web.dart'
    if (dart.library.io) 'download_service_io.dart'
    as impl;

/// [audioVersion] gives the audio version preferred now
/// (`MediaRepresentation.version`), read at each download; null, or none
/// given, is the original.
DownloadService createDownloadService({
  required DownloadRepository downloadRepository,
  required DownloadSettingsRepository settingsRepository,
  String? Function()? audioVersion,
}) => impl.createDownloadService(
  downloadRepository: downloadRepository,
  settingsRepository: settingsRepository,
  audioVersion: audioVersion,
);
