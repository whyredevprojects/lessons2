import 'package:data_models/data_models.dart';
import 'package:web/web.dart' as web;
import '../repository/download_repository.dart';
import '../repository/download_settings_repository.dart';
import 'download_service.dart';

/// No-op DownloadService for platforms that don't support background_downloader
/// (e.g. Flutter web, which can't use dart:isolate).
class StubDownloadService implements DownloadService {
  StubDownloadService({
    required this.downloadRepository,
    required this.settingsRepository,
  });

  @override
  final DownloadRepository downloadRepository;

  @override
  final DownloadSettingsRepository settingsRepository;

  @override
  Future<void> init() async {}

  @override
  Future<void> download(Lecture lecture) async {
    final media = lecture.representations.firstWhere(
      (m) => m.type == 'audio',
      orElse: () => lecture.representations.first,
    );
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
  String? localPath(String lectureId) => null;
}
