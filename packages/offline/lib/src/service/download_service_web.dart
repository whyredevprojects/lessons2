import 'package:data_models/data_models.dart';
import 'package:web/web.dart' as web;

import '../models/downloaded_lecture.dart';
import '../repository/download_repository.dart';
import '../repository/download_settings_repository.dart';
import 'download_service.dart';

DownloadService createDownloadService({
  required DownloadRepository downloadRepository,
  required DownloadSettingsRepository settingsRepository,
  String? Function()? audioVersion,
}) => WebDownloadService(
  downloadRepository: downloadRepository,
  settingsRepository: settingsRepository,
  audioVersion: audioVersion,
);

/// Web DownloadService that triggers a browser download via an anchor click.
/// Used on Flutter web, which can't use background_downloader (dart:isolate).
class WebDownloadService implements DownloadService {
  /// Takes the repositories so [createDownloadService] has one signature on
  /// every platform; web keeps no download records, so it ignores them.
  WebDownloadService({
    required DownloadRepository downloadRepository,
    required DownloadSettingsRepository settingsRepository,
    this._audioVersion,
  });

  final String? Function()? _audioVersion;

  @override
  Future<void> init() async {}

  @override
  Future<void> dispose() async {}

  @override
  Future<void> download(
    Lecture lecture, {
    bool auto = false,
    bool wifiOnly = false,
  }) async {
    // Automatic downloads aren't offered on web (nothing to manage).
    if (auto) return;
    final media = lecture.mediaFor(_audioVersion?.call());
    if (media == null) return;
    final anchor = web.HTMLAnchorElement()
      ..href = media.url
      ..download = '${lecture.id}.mp3'
      ..target = '_blank'
      ..rel = 'noopener';
    web.document.body!.appendChild(anchor);
    anchor.click();
    anchor.remove();
  }

  @override
  Future<void> cancel(String lectureId) async {}

  @override
  Future<void> delete(String lectureId) async {}

  @override
  List<DownloadedLecture> currentRecords() => const [];

  @override
  DownloadedLecture? record(String lectureId) => null;

  @override
  Future<void> removeAuto(String lectureId) async {}

  @override
  Future<void> requeueWaitingAuto({required bool wifiOnly}) async {}

  @override
  Future<void> forgetUnplayable(String lectureId) async {}

  @override
  Future<Uri?> localUri(String lectureId) async => null;

  @override
  bool get supportsCustomLocation => false;

  @override
  Future<bool> pickLocation() async => false;

  @override
  Future<void> clearLocation() async {}

  @override
  Future<int?> fileSize(String lectureId) async => null;
}
