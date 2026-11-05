import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

/// Settings held in memory; [updateAppSettings] stores synchronously but
/// echoes on [watchAppSettings] later, like the Hive store.
class _Settings extends FakeUserStateDataSource {
  @override
  Future<void> updateAppSettings(AppSettings settings) async {
    current = settings;
    scheduleMicrotask(() => super.updateAppSettings(settings));
  }
}

void main() {
  late _Settings store;
  late ProviderContainer container;

  setUp(() {
    store = _Settings();
    container = ProviderContainer(
      overrides: [userStateDataSourceProvider.overrideWithValue(store)],
    );
  });

  tearDown(() => container.dispose());

  AppSettingsNotifier notifier() =>
      container.read(appSettingsProvider.notifier);

  test('automatic downloads are off by default, Wi-Fi only on', () {
    final s = container.read(appSettingsProvider);
    expect(s.autoDownload, isFalse);
    expect(s.autoDownloadLookAhead, 2);
    expect(s.autoDownloadMaxKept, 10);
    expect(s.autoDownloadWifiOnly, isTrue);
  });

  test('look-ahead and keep-up-to are clamped to their ranges', () async {
    await notifier().setAutoDownloadLookAhead(9);
    expect(store.current.autoDownloadLookAhead, 5);
    await notifier().setAutoDownloadLookAhead(-1);
    expect(store.current.autoDownloadLookAhead, 0);
    await notifier().setAutoDownloadMaxKept(1);
    expect(store.current.autoDownloadMaxKept, 2);
    await notifier().setAutoDownloadMaxKept(50);
    expect(store.current.autoDownloadMaxKept, 20);
  });

  test('two quick changes to different settings keep both', () async {
    // Neither waits for the store to echo back into the provider's state.
    final a = notifier().setAutoDownload(true);
    final b = notifier().setAutoDownloadWifiOnly(false);
    await Future.wait([a, b]);
    expect(store.current.autoDownload, isTrue);
    expect(store.current.autoDownloadWifiOnly, isFalse);
  });

  group('appearance', () {
    test('reads saved names; unknown or missing names are system', () {
      expect(AppearanceMode.fromName('paper'), AppearanceMode.paper);
      expect(AppearanceMode.fromName('dark'), AppearanceMode.dark);
      expect(AppearanceMode.fromName('sepia'), AppearanceMode.system);
      expect(AppearanceMode.fromName(null), AppearanceMode.system);
    });

    test('paper is a light theme; system follows the device', () {
      expect(AppearanceMode.system.themeMode, ThemeMode.system);
      expect(AppearanceMode.light.themeMode, ThemeMode.light);
      expect(AppearanceMode.paper.themeMode, ThemeMode.light);
      expect(AppearanceMode.dark.themeMode, ThemeMode.dark);
    });

    test('follows the device by default', () {
      expect(container.read(appearanceModeProvider), AppearanceMode.system);
    });

    test('a chosen look is saved by name and read back', () async {
      await notifier().setAppearance(AppearanceMode.dark);
      expect(store.current.appearance, 'dark');
      await pumpEventQueue();
      expect(container.read(appearanceModeProvider), AppearanceMode.dark);
    });
  });
}
