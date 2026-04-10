// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'infrastructure_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(contentDataSource)
final contentDataSourceProvider = ContentDataSourceProvider._();

final class ContentDataSourceProvider
    extends
        $FunctionalProvider<
          ContentDataSource,
          ContentDataSource,
          ContentDataSource
        >
    with $Provider<ContentDataSource> {
  ContentDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contentDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contentDataSourceHash();

  @$internal
  @override
  $ProviderElement<ContentDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ContentDataSource create(Ref ref) {
    return contentDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ContentDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ContentDataSource>(value),
    );
  }
}

String _$contentDataSourceHash() => r'864fcf0b3f87da551cfb12e2191ae3d5fd152973';

@ProviderFor(userStateDataSource)
final userStateDataSourceProvider = UserStateDataSourceProvider._();

final class UserStateDataSourceProvider
    extends
        $FunctionalProvider<
          UserStateDataSource,
          UserStateDataSource,
          UserStateDataSource
        >
    with $Provider<UserStateDataSource> {
  UserStateDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userStateDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userStateDataSourceHash();

  @$internal
  @override
  $ProviderElement<UserStateDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UserStateDataSource create(Ref ref) {
    return userStateDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UserStateDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UserStateDataSource>(value),
    );
  }
}

String _$userStateDataSourceHash() =>
    r'f0cf5ba51558f8c9d2d49dc4a60f1691de455576';
