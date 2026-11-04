import '../storage/offline_hive.dart';

/// Where new downloads are saved: a folder the user picked, or app storage
/// when none is set.
class DownloadSettingsRepository {
  static const _locationKey = 'download_location_uri';
  static const _nameKey = 'download_location_name';

  /// The picked folder's URI as the picker returned it, or null for app
  /// storage.
  String? getLocationUri() => offlineSettingsBox.get(_locationKey);

  /// A name for the picked folder to show the user, or null when unknown.
  String? getLocationName() => offlineSettingsBox.get(_nameKey);

  Future<void> setLocation(String uri, {required String name}) async {
    await offlineSettingsBox.put(_locationKey, uri);
    await offlineSettingsBox.put(_nameKey, name);
  }

  Future<void> clearLocationUri() async {
    await offlineSettingsBox.delete(_locationKey);
    await offlineSettingsBox.delete(_nameKey);
  }
}
