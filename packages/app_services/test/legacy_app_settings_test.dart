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
    },
  );
}
