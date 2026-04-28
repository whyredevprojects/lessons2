import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

const _userPrefsBoxName = 'user_prefs';
const _cloudBannerDismissedKey = 'cloud_banner_dismissed';

/// Stream that emits whether the cloud-backup banner has been permanently
/// dismissed. Stored in a dedicated `user_prefs` Hive box, separate from
/// [UserStateDataSource] concerns.
final cloudBannerDismissedProvider = StreamProvider<bool>((ref) async* {
  final box = await Hive.openBox<bool>(_userPrefsBoxName);
  yield box.get(_cloudBannerDismissedKey, defaultValue: false) ?? false;
  yield* box
      .watch(key: _cloudBannerDismissedKey)
      .map((event) => event.deleted ? false : (event.value as bool? ?? false));
});

/// Permanently marks the cloud-backup banner as dismissed.
/// The banner will not reappear after app restart.
Future<void> dismissCloudBanner() async {
  final box = await Hive.openBox<bool>(_userPrefsBoxName);
  await box.put(_cloudBannerDismissedKey, true);
}
