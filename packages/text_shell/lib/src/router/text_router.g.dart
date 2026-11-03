// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'text_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Tabs, in order: the text (where the app opens), the lecture library
/// ("Classes"), favorites and progress.

@ProviderFor(textRouter)
final textRouterProvider = TextRouterProvider._();

/// Tabs, in order: the text (where the app opens), the lecture library
/// ("Classes"), favorites and progress.

final class TextRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Tabs, in order: the text (where the app opens), the lecture library
  /// ("Classes"), favorites and progress.
  TextRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textRouterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$textRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return textRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$textRouterHash() => r'054f7bf9758fd2dd26772fa1ed2a8a5d3032c8b5';
