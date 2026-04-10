// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorites_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$isFavoritedHash() => r'd308094a72b28ffb15c19b5091d5d9249550cf8d';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [isFavorited].
@ProviderFor(isFavorited)
const isFavoritedProvider = IsFavoritedFamily();

/// See also [isFavorited].
class IsFavoritedFamily extends Family<AsyncValue<bool>> {
  /// See also [isFavorited].
  const IsFavoritedFamily();

  /// See also [isFavorited].
  IsFavoritedProvider call(UserTarget target) {
    return IsFavoritedProvider(target);
  }

  @override
  IsFavoritedProvider getProviderOverride(
    covariant IsFavoritedProvider provider,
  ) {
    return call(provider.target);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'isFavoritedProvider';
}

/// See also [isFavorited].
class IsFavoritedProvider extends AutoDisposeStreamProvider<bool> {
  /// See also [isFavorited].
  IsFavoritedProvider(UserTarget target)
    : this._internal(
        (ref) => isFavorited(ref as IsFavoritedRef, target),
        from: isFavoritedProvider,
        name: r'isFavoritedProvider',
        debugGetCreateSourceHash:
            const bool.fromEnvironment('dart.vm.product')
                ? null
                : _$isFavoritedHash,
        dependencies: IsFavoritedFamily._dependencies,
        allTransitiveDependencies: IsFavoritedFamily._allTransitiveDependencies,
        target: target,
      );

  IsFavoritedProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.target,
  }) : super.internal();

  final UserTarget target;

  @override
  Override overrideWith(Stream<bool> Function(IsFavoritedRef provider) create) {
    return ProviderOverride(
      origin: this,
      override: IsFavoritedProvider._internal(
        (ref) => create(ref as IsFavoritedRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        target: target,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<bool> createElement() {
    return _IsFavoritedProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is IsFavoritedProvider && other.target == target;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, target.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin IsFavoritedRef on AutoDisposeStreamProviderRef<bool> {
  /// The parameter `target` of this provider.
  UserTarget get target;
}

class _IsFavoritedProviderElement extends AutoDisposeStreamProviderElement<bool>
    with IsFavoritedRef {
  _IsFavoritedProviderElement(super.provider);

  @override
  UserTarget get target => (origin as IsFavoritedProvider).target;
}

String _$favoritesNotifierHash() => r'bfa028417b72c6a23d680b621bb83b24778e2834';

/// See also [FavoritesNotifier].
@ProviderFor(FavoritesNotifier)
final favoritesNotifierProvider = AutoDisposeStreamNotifierProvider<
  FavoritesNotifier,
  List<FavoriteItem>
>.internal(
  FavoritesNotifier.new,
  name: r'favoritesNotifierProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$favoritesNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$FavoritesNotifier = AutoDisposeStreamNotifier<List<FavoriteItem>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
