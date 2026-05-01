// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'navigation_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(navigationChildren)
final navigationChildrenProvider = NavigationChildrenFamily._();

final class NavigationChildrenProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<NavigationChild>>,
          List<NavigationChild>,
          FutureOr<List<NavigationChild>>
        >
    with
        $FutureModifier<List<NavigationChild>>,
        $FutureProvider<List<NavigationChild>> {
  NavigationChildrenProvider._({
    required NavigationChildrenFamily super.from,
    required UserTarget super.argument,
  }) : super(
         retry: null,
         name: r'navigationChildrenProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$navigationChildrenHash();

  @override
  String toString() {
    return r'navigationChildrenProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<NavigationChild>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<NavigationChild>> create(Ref ref) {
    final argument = this.argument as UserTarget;
    return navigationChildren(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is NavigationChildrenProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$navigationChildrenHash() =>
    r'e37d5539856d246eabb42166c19c0eeb31fe4af6';

final class NavigationChildrenFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<List<NavigationChild>>, UserTarget> {
  NavigationChildrenFamily._()
    : super(
        retry: null,
        name: r'navigationChildrenProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  NavigationChildrenProvider call(UserTarget target) =>
      NavigationChildrenProvider._(argument: target, from: this);

  @override
  String toString() => r'navigationChildrenProvider';
}

@ProviderFor(breadcrumbs)
final breadcrumbsProvider = BreadcrumbsFamily._();

final class BreadcrumbsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<NavigationCrumb>>,
          List<NavigationCrumb>,
          FutureOr<List<NavigationCrumb>>
        >
    with
        $FutureModifier<List<NavigationCrumb>>,
        $FutureProvider<List<NavigationCrumb>> {
  BreadcrumbsProvider._({
    required BreadcrumbsFamily super.from,
    required UserTarget super.argument,
  }) : super(
         retry: null,
         name: r'breadcrumbsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$breadcrumbsHash();

  @override
  String toString() {
    return r'breadcrumbsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<NavigationCrumb>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<NavigationCrumb>> create(Ref ref) {
    final argument = this.argument as UserTarget;
    return breadcrumbs(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BreadcrumbsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$breadcrumbsHash() => r'dd7558933ab7d3985e236809bc3666d7db551ae0';

final class BreadcrumbsFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<List<NavigationCrumb>>, UserTarget> {
  BreadcrumbsFamily._()
    : super(
        retry: null,
        name: r'breadcrumbsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  BreadcrumbsProvider call(UserTarget destination) =>
      BreadcrumbsProvider._(argument: destination, from: this);

  @override
  String toString() => r'breadcrumbsProvider';
}
