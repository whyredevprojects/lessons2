// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'text_playback.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(textPlayback)
final textPlaybackProvider = TextPlaybackProvider._();

final class TextPlaybackProvider
    extends $FunctionalProvider<TextPlayback, TextPlayback, TextPlayback>
    with $Provider<TextPlayback> {
  TextPlaybackProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textPlaybackProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$textPlaybackHash();

  @$internal
  @override
  $ProviderElement<TextPlayback> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TextPlayback create(Ref ref) {
    return textPlayback(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TextPlayback value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TextPlayback>(value),
    );
  }
}

String _$textPlaybackHash() => r'2ca7c9cbe46941047825ea70a1624a8c1d3220b2';
