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

/// The chapter the playing class is followed in: the followed chapter when
/// the class reads it, else the class's first aligned chapter; null when
/// nothing plays or the class reads no chapter.

@ProviderFor(playingChapter)
final playingChapterProvider = PlayingChapterProvider._();

/// The chapter the playing class is followed in: the followed chapter when
/// the class reads it, else the class's first aligned chapter; null when
/// nothing plays or the class reads no chapter.

final class PlayingChapterProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The chapter the playing class is followed in: the followed chapter when
  /// the class reads it, else the class's first aligned chapter; null when
  /// nothing plays or the class reads no chapter.
  PlayingChapterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playingChapterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playingChapterHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return playingChapter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$playingChapterHash() => r'8c57b1b7cab8178c492e9edfd259962bff3e7803';
