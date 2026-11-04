import 'dart:async';

import '../storage/offline_hive.dart';

/// A download location: the picked folder's URI and name, or both null for
/// app storage.
typedef DownloadLocation = ({String? uri, String? name});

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

  DownloadLocation _current() =>
      (uri: getLocationUri(), name: getLocationName());

  /// The location now, then again whenever it changes. Subscribes to the
  /// box before reading the current value, so a change made right after
  /// listening is never missed.
  Stream<DownloadLocation> watch() {
    late StreamController<DownloadLocation> controller;
    StreamSubscription<Object?>? sub;
    controller = StreamController<DownloadLocation>(
      onListen: () {
        sub = offlineSettingsBox.watch().listen((event) {
          if (event.key == _locationKey || event.key == _nameKey) {
            controller.add(_current());
          }
        }, onError: controller.addError);
        controller.add(_current());
      },
      onPause: () => sub?.pause(),
      onResume: () => sub?.resume(),
      onCancel: () => sub?.cancel(),
    );
    return controller.stream.distinct();
  }

  // Both keys go in one write, so [watch] never reads one changed and the
  // other not.
  Future<void> setLocation(String uri, {required String name}) =>
      offlineSettingsBox.putAll({_locationKey: uri, _nameKey: name});

  Future<void> clearLocation() =>
      offlineSettingsBox.deleteAll([_locationKey, _nameKey]);
}
