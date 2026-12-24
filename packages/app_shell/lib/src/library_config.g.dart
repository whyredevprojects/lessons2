// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_config.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's [LibraryConfig]; an app overrides it with its own.

@ProviderFor(libraryConfig)
final libraryConfigProvider = LibraryConfigProvider._();

/// The app's [LibraryConfig]; an app overrides it with its own.

final class LibraryConfigProvider
    extends $FunctionalProvider<LibraryConfig, LibraryConfig, LibraryConfig>
    with $Provider<LibraryConfig> {
  /// The app's [LibraryConfig]; an app overrides it with its own.
  LibraryConfigProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryConfigProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryConfigHash();

  @$internal
  @override
  $ProviderElement<LibraryConfig> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LibraryConfig create(Ref ref) {
    return libraryConfig(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LibraryConfig value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LibraryConfig>(value),
    );
  }
}

String _$libraryConfigHash() => r'95f544e05435192d09453fb6f6a74c896a9c250b';
