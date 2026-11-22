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

/// The app's [ReaderPlugin]s, in its order, set by `textShellOverrides`.

@ProviderFor(readerPlugins)
final readerPluginsProvider = ReaderPluginsProvider._();

/// The app's [ReaderPlugin]s, in its order, set by `textShellOverrides`.

final class ReaderPluginsProvider
    extends
        $FunctionalProvider<
          List<ReaderPlugin>,
          List<ReaderPlugin>,
          List<ReaderPlugin>
        >
    with $Provider<List<ReaderPlugin>> {
  /// The app's [ReaderPlugin]s, in its order, set by `textShellOverrides`.
  ReaderPluginsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerPluginsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readerPluginsHash();

  @$internal
  @override
  $ProviderElement<List<ReaderPlugin>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<ReaderPlugin> create(Ref ref) {
    return readerPlugins(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ReaderPlugin> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ReaderPlugin>>(value),
    );
  }
}

String _$readerPluginsHash() => r'9c29a5888b3d17412ff50558128c6b9867bfc44c';
