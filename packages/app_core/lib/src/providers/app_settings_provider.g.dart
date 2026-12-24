// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AppSettingsNotifier)
final appSettingsProvider = AppSettingsNotifierProvider._();

final class AppSettingsNotifierProvider
    extends $NotifierProvider<AppSettingsNotifier, AppSettings> {
  AppSettingsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appSettingsNotifierHash();

  @$internal
  @override
  AppSettingsNotifier create() => AppSettingsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppSettings>(value),
    );
  }
}

String _$appSettingsNotifierHash() =>
    r'a27902e8976e13bc44ce7a41cc5c211bf4862f47';

abstract class _$AppSettingsNotifier extends $Notifier<AppSettings> {
  AppSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppSettings, AppSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppSettings, AppSettings>,
              AppSettings,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The app-wide look, from the saved [AppSettings.appearance].

@ProviderFor(appearanceMode)
final appearanceModeProvider = AppearanceModeProvider._();

/// The app-wide look, from the saved [AppSettings.appearance].

final class AppearanceModeProvider
    extends $FunctionalProvider<AppearanceMode, AppearanceMode, AppearanceMode>
    with $Provider<AppearanceMode> {
  /// The app-wide look, from the saved [AppSettings.appearance].
  AppearanceModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appearanceModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appearanceModeHash();

  @$internal
  @override
  $ProviderElement<AppearanceMode> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppearanceMode create(Ref ref) {
    return appearanceMode(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppearanceMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppearanceMode>(value),
    );
  }
}

String _$appearanceModeHash() => r'b1f84caaa522328b7fd9d00e2d2f9d03236891f5';
