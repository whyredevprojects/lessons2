import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import '../../hive/hive_registrar.g.dart';
import '../models/downloaded_lecture.dart';

const _downloadsBoxName = 'offline_downloads';
const _settingsBoxName = 'offline_settings';

Future<void> initOfflineHive() async {
  if (!Hive.isAdapterRegistered(10)) {
    Hive.registerAdapters();
  }
  await Hive.openBox<DownloadedLecture>(_downloadsBoxName);
  await Hive.openBox<String>(_settingsBoxName);
}

Box<DownloadedLecture> get downloadsBox =>
    Hive.box<DownloadedLecture>(_downloadsBoxName);

Box<String> get offlineSettingsBox =>
    Hive.box<String>(_settingsBoxName);
