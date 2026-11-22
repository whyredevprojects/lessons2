// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plugin_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's [TextLayout], set by `textShellOverrides`.

@ProviderFor(textLayout)
final textLayoutProvider = TextLayoutProvider._();

/// The app's [TextLayout], set by `textShellOverrides`.

final class TextLayoutProvider
    extends $FunctionalProvider<TextLayout, TextLayout, TextLayout>
    with $Provider<TextLayout> {
  /// The app's [TextLayout], set by `textShellOverrides`.
  TextLayoutProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textLayoutProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$textLayoutHash();

  @$internal
  @override
  $ProviderElement<TextLayout> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TextLayout create(Ref ref) {
    return textLayout(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TextLayout value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TextLayout>(value),
    );
  }
}

String _$textLayoutHash() => r'39347b6860f2c7fd5cddc0efce4dd552b70a9ed3';
