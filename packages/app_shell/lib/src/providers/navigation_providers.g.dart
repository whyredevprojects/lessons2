// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'navigation_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$navigationChildrenHash() =>
    r'24d00dac62d82d589775d761c6f66d65af4f76b5';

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

/// See also [navigationChildren].
@ProviderFor(navigationChildren)
const navigationChildrenProvider = NavigationChildrenFamily();

/// See also [navigationChildren].
class NavigationChildrenFamily
    extends Family<AsyncValue<List<NavigationChild>>> {
  /// See also [navigationChildren].
  const NavigationChildrenFamily();

  /// See also [navigationChildren].
  NavigationChildrenProvider call(String tagId) {
    return NavigationChildrenProvider(tagId);
  }

  @override
  NavigationChildrenProvider getProviderOverride(
    covariant NavigationChildrenProvider provider,
  ) {
    return call(provider.tagId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'navigationChildrenProvider';
}

/// See also [navigationChildren].
class NavigationChildrenProvider
    extends AutoDisposeFutureProvider<List<NavigationChild>> {
  /// See also [navigationChildren].
  NavigationChildrenProvider(String tagId)
    : this._internal(
        (ref) => navigationChildren(ref as NavigationChildrenRef, tagId),
        from: navigationChildrenProvider,
        name: r'navigationChildrenProvider',
        debugGetCreateSourceHash:
            const bool.fromEnvironment('dart.vm.product')
                ? null
                : _$navigationChildrenHash,
        dependencies: NavigationChildrenFamily._dependencies,
        allTransitiveDependencies:
            NavigationChildrenFamily._allTransitiveDependencies,
        tagId: tagId,
      );

  NavigationChildrenProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.tagId,
  }) : super.internal();

  final String tagId;

  @override
  Override overrideWith(
    FutureOr<List<NavigationChild>> Function(NavigationChildrenRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: NavigationChildrenProvider._internal(
        (ref) => create(ref as NavigationChildrenRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        tagId: tagId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<NavigationChild>> createElement() {
    return _NavigationChildrenProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is NavigationChildrenProvider && other.tagId == tagId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, tagId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin NavigationChildrenRef
    on AutoDisposeFutureProviderRef<List<NavigationChild>> {
  /// The parameter `tagId` of this provider.
  String get tagId;
}

class _NavigationChildrenProviderElement
    extends AutoDisposeFutureProviderElement<List<NavigationChild>>
    with NavigationChildrenRef {
  _NavigationChildrenProviderElement(super.provider);

  @override
  String get tagId => (origin as NavigationChildrenProvider).tagId;
}

String _$breadcrumbsHash() => r'7417207b261ad11b4ced60bd2fa7cb0c20f117a2';

/// See also [breadcrumbs].
@ProviderFor(breadcrumbs)
const breadcrumbsProvider = BreadcrumbsFamily();

/// See also [breadcrumbs].
class BreadcrumbsFamily extends Family<AsyncValue<List<NavigationCrumb>>> {
  /// See also [breadcrumbs].
  const BreadcrumbsFamily();

  /// See also [breadcrumbs].
  BreadcrumbsProvider call(List<String> tagIds) {
    return BreadcrumbsProvider(tagIds);
  }

  @override
  BreadcrumbsProvider getProviderOverride(
    covariant BreadcrumbsProvider provider,
  ) {
    return call(provider.tagIds);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'breadcrumbsProvider';
}

/// See also [breadcrumbs].
class BreadcrumbsProvider
    extends AutoDisposeFutureProvider<List<NavigationCrumb>> {
  /// See also [breadcrumbs].
  BreadcrumbsProvider(List<String> tagIds)
    : this._internal(
        (ref) => breadcrumbs(ref as BreadcrumbsRef, tagIds),
        from: breadcrumbsProvider,
        name: r'breadcrumbsProvider',
        debugGetCreateSourceHash:
            const bool.fromEnvironment('dart.vm.product')
                ? null
                : _$breadcrumbsHash,
        dependencies: BreadcrumbsFamily._dependencies,
        allTransitiveDependencies: BreadcrumbsFamily._allTransitiveDependencies,
        tagIds: tagIds,
      );

  BreadcrumbsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.tagIds,
  }) : super.internal();

  final List<String> tagIds;

  @override
  Override overrideWith(
    FutureOr<List<NavigationCrumb>> Function(BreadcrumbsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: BreadcrumbsProvider._internal(
        (ref) => create(ref as BreadcrumbsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        tagIds: tagIds,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<NavigationCrumb>> createElement() {
    return _BreadcrumbsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is BreadcrumbsProvider && other.tagIds == tagIds;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, tagIds.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin BreadcrumbsRef on AutoDisposeFutureProviderRef<List<NavigationCrumb>> {
  /// The parameter `tagIds` of this provider.
  List<String> get tagIds;
}

class _BreadcrumbsProviderElement
    extends AutoDisposeFutureProviderElement<List<NavigationCrumb>>
    with BreadcrumbsRef {
  _BreadcrumbsProviderElement(super.provider);

  @override
  List<String> get tagIds => (origin as BreadcrumbsProvider).tagIds;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
