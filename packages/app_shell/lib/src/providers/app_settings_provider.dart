import 'dart:async';

import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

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

  Future<void> setStartDestination(String destination) async {
    await ref
        .read(userStateDataSourceProvider)
        .updateAppSettings(state.copyWith(startDestination: destination));
  }

  Future<void> setAutoplayNext(bool value) async {
    await ref
        .read(userStateDataSourceProvider)
        .updateAppSettings(state.copyWith(autoplayNext: value));
  }
}

@riverpod
String startDestination(Ref ref) =>
    ref.watch(appSettingsProvider).effectiveStartDestination;
