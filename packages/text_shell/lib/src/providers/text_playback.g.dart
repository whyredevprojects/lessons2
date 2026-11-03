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

/// The [StartOffer] standing, shown as a button in the player area (the
/// site's "From start of class" button). It goes when taken, on the next
/// line tap, when another class is loaded, or, once playback has reached
/// the line, when playback is past [StartOffer.until] or before the offered
/// start; nothing else times it out.

@ProviderFor(FromStartOffer)
final fromStartOfferProvider = FromStartOfferProvider._();

/// The [StartOffer] standing, shown as a button in the player area (the
/// site's "From start of class" button). It goes when taken, on the next
/// line tap, when another class is loaded, or, once playback has reached
/// the line, when playback is past [StartOffer.until] or before the offered
/// start; nothing else times it out.
final class FromStartOfferProvider
    extends $NotifierProvider<FromStartOffer, StartOffer?> {
  /// The [StartOffer] standing, shown as a button in the player area (the
  /// site's "From start of class" button). It goes when taken, on the next
  /// line tap, when another class is loaded, or, once playback has reached
  /// the line, when playback is past [StartOffer.until] or before the offered
  /// start; nothing else times it out.
  FromStartOfferProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fromStartOfferProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fromStartOfferHash();

  @$internal
  @override
  FromStartOffer create() => FromStartOffer();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StartOffer? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StartOffer?>(value),
    );
  }
}

String _$fromStartOfferHash() => r'620269d6c06842d176c040a93cbf0120b4f1834b';

/// The [StartOffer] standing, shown as a button in the player area (the
/// site's "From start of class" button). It goes when taken, on the next
/// line tap, when another class is loaded, or, once playback has reached
/// the line, when playback is past [StartOffer.until] or before the offered
/// start; nothing else times it out.

abstract class _$FromStartOffer extends $Notifier<StartOffer?> {
  StartOffer? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<StartOffer?, StartOffer?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<StartOffer?, StartOffer?>,
              StartOffer?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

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

String _$playingChapterHash() => r'fd920152778d56feced1cf328646cf1dddbcca37';
