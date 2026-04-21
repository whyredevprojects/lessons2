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
    required String super.argument,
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
    final argument = this.argument as String;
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
    r'24d00dac62d82d589775d761c6f66d65af4f76b5';

final class NavigationChildrenFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<NavigationChild>>, String> {
  NavigationChildrenFamily._()
    : super(
        retry: null,
        name: r'navigationChildrenProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  NavigationChildrenProvider call(String tagId) =>
      NavigationChildrenProvider._(argument: tagId, from: this);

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
    required List<String> super.argument,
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
    final argument = this.argument as List<String>;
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

String _$breadcrumbsHash() => r'7417207b261ad11b4ced60bd2fa7cb0c20f117a2';

final class BreadcrumbsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<NavigationCrumb>>,
          List<String>
        > {
  BreadcrumbsFamily._()
    : super(
        retry: null,
        name: r'breadcrumbsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  BreadcrumbsProvider call(List<String> tagIds) =>
      BreadcrumbsProvider._(argument: tagIds, from: this);

  @override
  String toString() => r'breadcrumbsProvider';
}

@ProviderFor(primaryAncestry)
final primaryAncestryProvider = PrimaryAncestryFamily._();

final class PrimaryAncestryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  PrimaryAncestryProvider._({
    required PrimaryAncestryFamily super.from,
    required UserTarget super.argument,
  }) : super(
         retry: null,
         name: r'primaryAncestryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$primaryAncestryHash();

  @override
  String toString() {
    return r'primaryAncestryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    final argument = this.argument as UserTarget;
    return primaryAncestry(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PrimaryAncestryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$primaryAncestryHash() =>
    r'0000000000000000000000000000000000000000';

final class PrimaryAncestryFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<String>>, UserTarget> {
  PrimaryAncestryFamily._()
    : super(
        retry: null,
        name: r'primaryAncestryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PrimaryAncestryProvider call(UserTarget target) =>
      PrimaryAncestryProvider._(argument: target, from: this);

  @override
  String toString() => r'primaryAncestryProvider';
}
