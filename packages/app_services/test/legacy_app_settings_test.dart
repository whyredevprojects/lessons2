import 'dart:io';

import 'package:app_services/app_services.dart';
import 'package:app_services/hive/hive_adapters.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';

/// Writes [AppSettings] the way builds before automatic downloads did:
/// fields 0–1 only.
class _LegacyAdapter extends TypeAdapter<AppSettings> {
  @override
  final typeId = 6;

  @override
  AppSettings read(BinaryReader reader) => throw UnimplementedError();

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.startDestination)
      ..writeByte(1)
      ..write(obj.autoplayNext);
  }
}

/// Writes [AppSettings] the way builds before the appearance setting did:
/// fields 0–5.
class _PreAppearanceAdapter extends TypeAdapter<AppSettings> {
  @override
  final typeId = 6;

  @override
  AppSettings read(BinaryReader reader) => throw UnimplementedError();

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.startDestination)
      ..writeByte(1)
      ..write(obj.autoplayNext)
      ..writeByte(2)
      ..write(obj.autoDownload)
      ..writeByte(3)
      ..write(obj.autoDownloadLookAhead)
      ..writeByte(4)
      ..write(obj.autoDownloadMaxKept)
      ..writeByte(5)
      ..write(obj.autoDownloadWifiOnly);
  }
}

void main() {
  late Directory tmpDir;

  setUpAll(() async {
    // initWithPath registers the generated adapters only once per process;
    // do that first so the test can override typeId 6 afterwards.
    final dir = await Directory.systemTemp.createTemp('legacy_settings_setup');
    await LocalUserStateDataSource.initWithPath(dir.path);
    await Hive.close();
    await dir.delete(recursive: true);
  });

  setUp(() async {
    tmpDir = await Directory.systemTemp.createTemp('legacy_settings_test');
    Hive.init(tmpDir.path);
  });

  tearDown(() async {
    await Hive.close();
    await tmpDir.delete(recursive: true);
  });

  test(
    'settings from an older build read the new fields as defaults',
    () async {
      Hive.registerAdapter(_LegacyAdapter(), override: true);
      final box = await Hive.openBox<AppSettings>('app_settings');
      await box.put(
        'current',
        const AppSettings(startDestination: 'reader', autoplayNext: false),
      );
      await box.close();
      Hive.registerAdapter(AppSettingsAdapter(), override: true);

      final source = await LocalUserStateDataSource.initWithPath(tmpDir.path);
      final settings = source.appSettings;
      expect(settings.startDestination, 'reader');
      expect(settings.autoplayNext, isFalse);
      expect(settings.autoDownload, isFalse);
      expect(settings.autoDownloadLookAhead, 2);
      expect(settings.autoDownloadMaxKept, 10);
      expect(settings.autoDownloadWifiOnly, isTrue);
      expect(settings.appearance, 'system');
    },
  );

  test('settings saved before the appearance setting read it as system, '
      'keeping the rest', () async {
    Hive.registerAdapter(_PreAppearanceAdapter(), override: true);
    final box = await Hive.openBox<AppSettings>('app_settings');
    await box.put(
      'current',
      const AppSettings(autoDownload: true, autoDownloadMaxKept: 7),
    );
    await box.close();
    Hive.registerAdapter(AppSettingsAdapter(), override: true);

    final source = await LocalUserStateDataSource.initWithPath(tmpDir.path);
    final settings = source.appSettings;
    expect(settings.appearance, 'system');
    expect(settings.areaId, isNull);
    expect(settings.autoDownload, isTrue);
    expect(settings.autoDownloadMaxKept, 7);
  });

  test('later settings survive a restart', () async {
    Hive.registerAdapter(AppSettingsAdapter(), override: true);
    final first = await LocalUserStateDataSource.initWithPath(tmpDir.path);
    await first.updateAppSettings(
      const AppSettings(appearance: 'paper', areaId: 'yi', audioVersion: 'v'),
    );
    await Hive.close();

    final again = await LocalUserStateDataSource.initWithPath(tmpDir.path);
    expect(again.appSettings.appearance, 'paper');
    expect(again.appSettings.areaId, 'yi');
    expect(again.appSettings.audioVersion, 'v');
  });
}
