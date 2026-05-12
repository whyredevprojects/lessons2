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
    r'de2734fa786e355d6ae00b5a7b9427f8df823dd9';

abstract class _$AppSettingsNotifier extends $Notifier<AppSettings> {
  AppSettings build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AppSettings, AppSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppSettings, AppSettings>,
              AppSettings,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Resolves the persisted start destination to a typed [NavDestination].
/// Unknown values fall back to [NavDestination.home].

@ProviderFor(startDestination)
final startDestinationProvider = StartDestinationProvider._();

/// Resolves the persisted start destination to a typed [NavDestination].
/// Unknown values fall back to [NavDestination.home].

final class StartDestinationProvider
    extends $FunctionalProvider<NavDestination, NavDestination, NavDestination>
    with $Provider<NavDestination> {
  /// Resolves the persisted start destination to a typed [NavDestination].
  /// Unknown values fall back to [NavDestination.home].
  StartDestinationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'startDestinationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$startDestinationHash();

  @$internal
  @override
  $ProviderElement<NavDestination> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NavDestination create(Ref ref) {
    return startDestination(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NavDestination value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NavDestination>(value),
    );
  }
}

String _$startDestinationHash() => r'caca4382bb223e28c555ac17acb0e0feee394d83';
