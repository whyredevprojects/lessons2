import 'dart:async';

import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../appearance.dart';
import 'infrastructure_providers.dart';

part 'app_settings_provider.g.dart';

@Riverpod(keepAlive: true)
class AppSettingsNotifier extends _$AppSettingsNotifier {
  StreamSubscription<AppSettings>? _sub;

  @override
  AppSettings build() {
    final dataSource = ref.watch(userStateDataSourceProvider);
    _sub?.cancel();
    _sub = dataSource.watchAppSettings().listen((s) => state = s);
    ref.onDispose(() => _sub?.cancel());
    return dataSource.appSettings;
  }

  /// Saves the tab the app opens on, by name. Each shell resolves the name
  /// to one of its own tabs (unknown names fall back to its first tab).
  Future<void> setStartDestination(String name) =>
      _update((s) => s.copyWith(startDestination: name));

  Future<void> setAutoplayNext(bool value) =>
      _update((s) => s.copyWith(autoplayNext: value));

  Future<void> setAutoDownload(bool value) =>
      _update((s) => s.copyWith(autoDownload: value));

  Future<void> setAutoDownloadLookAhead(int value) => _update(
    (s) => s.copyWith(
      autoDownloadLookAhead: value.clamp(0, kAutoDownloadLookAheadMax),
    ),
  );

  Future<void> setAutoDownloadMaxKept(int value) => _update(
    (s) => s.copyWith(
      autoDownloadMaxKept: value.clamp(
        kAutoDownloadMaxKeptMin,
        kAutoDownloadMaxKeptMax,
      ),
    ),
  );

  Future<void> setAutoDownloadWifiOnly(bool value) =>
      _update((s) => s.copyWith(autoDownloadWifiOnly: value));

  /// Saves the app-wide look.
  Future<void> setAppearance(AppearanceMode mode) =>
      _update((s) => s.copyWith(appearance: mode.name));

  /// Saves the interface's language; null follows the device.
  Future<void> setLanguage(InterfaceLanguage? language) =>
      _update((s) => s.copyWith(language: language?.code ?? 'system'));

  /// Saves the audio version to prefer; null for the original.
  Future<void> setAudioVersion(String? version) =>
      _update((s) => s.copyWith(audioVersion: version));

  /// Applies [change] to the stored settings, read now rather than from
  /// [state] (which follows the store asynchronously): two quick changes to
  /// different fields must not lose one.
  Future<void> _update(AppSettings Function(AppSettings) change) {
    final dataSource = ref.read(userStateDataSourceProvider);
    return dataSource.updateAppSettings(change(dataSource.appSettings));
  }
}

/// The app-wide look, from the saved [AppSettings.appearance].
@Riverpod(keepAlive: true)
AppearanceMode appearanceMode(Ref ref) => AppearanceMode.fromName(
  ref.watch(appSettingsProvider.select((s) => s.appearance)),
);
