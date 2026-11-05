// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'text_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Tabs, in order ([TextTab]): the text, the lecture library ("Classes"),
/// favorites and progress; the Downloads page opens over them. The app
/// opens on the saved start screen (a long-press on a tab), the text by
/// default; the text opens at the last place read, else at the contents.
// Kept alive: one router for the app's life (a new one would lose the
// navigation stack); disposed with the container.

@ProviderFor(textRouter)
final textRouterProvider = TextRouterProvider._();

/// Tabs, in order ([TextTab]): the text, the lecture library ("Classes"),
/// favorites and progress; the Downloads page opens over them. The app
/// opens on the saved start screen (a long-press on a tab), the text by
/// default; the text opens at the last place read, else at the contents.
// Kept alive: one router for the app's life (a new one would lose the
// navigation stack); disposed with the container.

final class TextRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Tabs, in order ([TextTab]): the text, the lecture library ("Classes"),
  /// favorites and progress; the Downloads page opens over them. The app
  /// opens on the saved start screen (a long-press on a tab), the text by
  /// default; the text opens at the last place read, else at the contents.
  // Kept alive: one router for the app's life (a new one would lose the
  // navigation stack); disposed with the container.
  TextRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textRouterProvider',
        isAutoDispose: false,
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

String _$textRouterHash() => r'0681001301729731d0c29ab114acc7466713757f';
