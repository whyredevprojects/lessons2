import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline/offline.dart';

/// Offers a custom location (the plain fake doesn't).
class _LocatingDownloads extends FakeDownloadService {
  _LocatingDownloads() : super(locations: FakeDownloadSettingsRepository());

  @override
  bool get supportsCustomLocation => true;
}

ProviderContainer _container(
  FakeDownloadService service, {
  bool supported = true,
}) {
  final container = ProviderContainer(
    overrides: [
      downloadsSupportedProvider.overrideWithValue(supported),
      downloadServiceProvider.overrideWithValue(service),
      downloadSettingsRepositoryProvider.overrideWithValue(
        service.locations ?? FakeDownloadSettingsRepository(),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  const appStorage = (uri: null, name: null);

  group('downloadLocationProvider', () {
    test('follows the stored location as it changes', () async {
      final service = _LocatingDownloads();
      final container = _container(service);
      final seen = <DownloadLocation?>[];
      container.listen(
        downloadLocationProvider,
        (_, next) => seen.add(next.value),
        fireImmediately: true,
      );
      await pumpEventQueue();
      expect(seen.last, appStorage);

      await service.locations!.setLocation('content://m', name: 'Music');
      await pumpEventQueue();
      expect(seen.last, (uri: 'content://m', name: 'Music'));

      await service.clearLocation();
      await pumpEventQueue();
      expect(seen.last, appStorage);
      expect(service.locationClears, 1);
    });

    test('is app storage where the service offers no custom location, '
        'whatever is stored', () async {
      final locations = FakeDownloadSettingsRepository();
      await locations.setLocation('content://m', name: 'Music');
      final service = FakeDownloadService(locations: locations);
      final container = _container(service);
      container.listen(downloadLocationProvider, (_, __) {});
      await pumpEventQueue();
      expect(container.read(downloadLocationProvider).value, appStorage);
    });

    test('is app storage where downloads are not supported', () async {
      final service = _LocatingDownloads();
      await service.locations!.setLocation('content://m', name: 'Music');
      final container = _container(service, supported: false);
      container.listen(downloadLocationProvider, (_, __) {});
      await pumpEventQueue();
      expect(container.read(downloadLocationProvider).value, appStorage);
    });
  });

  group('downloadFileSizeProvider', () {
    test("is the service's size, null when it has none", () async {
      final service = FakeDownloadService()..sizes['a'] = 1234;
      final container = _container(service);
      expect(await container.read(downloadFileSizeProvider('a').future), 1234);
      expect(
        await container.read(downloadFileSizeProvider('b').future),
        isNull,
      );
    });
  });
}
