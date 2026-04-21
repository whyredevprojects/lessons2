import '../storage/offline_hive.dart';

class DownloadSettingsRepository {
  static const _locationKey = 'download_location_uri';

  String? getLocationUri() => offlineSettingsBox.get(_locationKey);

  Future<void> setLocationUri(String uri) =>
      offlineSettingsBox.put(_locationKey, uri);

  Future<void> clearLocationUri() => offlineSettingsBox.delete(_locationKey);
}
