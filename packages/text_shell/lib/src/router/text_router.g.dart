// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'text_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The tabs ([textTabsProvider]); the Downloads page opens over them. The app
/// opens on the saved start screen (a long-press on a tab), the text by
/// default; the text opens at the last place read, else at the contents.

@ProviderFor(textRouter)
final textRouterProvider = TextRouterProvider._();

/// The tabs ([textTabsProvider]); the Downloads page opens over them. The app
/// opens on the saved start screen (a long-press on a tab), the text by
/// default; the text opens at the last place read, else at the contents.

final class TextRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// The tabs ([textTabsProvider]); the Downloads page opens over them. The app
  /// opens on the saved start screen (a long-press on a tab), the text by
  /// default; the text opens at the last place read, else at the contents.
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

String _$textRouterHash() => r'7f43619ac15aed0ea52e056428036d127820cf91';
