// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(homeData)
final homeDataProvider = HomeDataProvider._();

final class HomeDataProvider
    extends
        $FunctionalProvider<AsyncValue<HomeData>, HomeData, FutureOr<HomeData>>
    with $FutureModifier<HomeData>, $FutureProvider<HomeData> {
  HomeDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeDataHash();

  @$internal
  @override
  $FutureProviderElement<HomeData> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<HomeData> create(Ref ref) {
    return homeData(ref);
  }
}

String _$homeDataHash() => r'c470d641dbd2d60c7ba36a3a33a97775d55bf648';

/// The catalog area being browsed; null while the catalog loads, when it
/// has no areas, and until the listener chooses one.

@ProviderFor(currentArea)
final currentAreaProvider = CurrentAreaProvider._();

/// The catalog area being browsed; null while the catalog loads, when it
/// has no areas, and until the listener chooses one.

final class CurrentAreaProvider
    extends $FunctionalProvider<ContentArea?, ContentArea?, ContentArea?>
    with $Provider<ContentArea?> {
  /// The catalog area being browsed; null while the catalog loads, when it
  /// has no areas, and until the listener chooses one.
  CurrentAreaProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentAreaProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentAreaHash();

  @$internal
  @override
  $ProviderElement<ContentArea?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ContentArea? create(Ref ref) {
    return currentArea(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ContentArea? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ContentArea?>(value),
    );
  }
}

String _$currentAreaHash() => r'2349f0b2f91aaaccb757f8c49ebec49b07b38f35';
