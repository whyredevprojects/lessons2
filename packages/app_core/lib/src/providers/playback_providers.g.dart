// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(audioPlayerPort)
final audioPlayerPortProvider = AudioPlayerPortProvider._();

final class AudioPlayerPortProvider
    extends
        $FunctionalProvider<AudioPlayerPort, AudioPlayerPort, AudioPlayerPort>
    with $Provider<AudioPlayerPort> {
  AudioPlayerPortProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioPlayerPortProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioPlayerPortHash();

  @$internal
  @override
  $ProviderElement<AudioPlayerPort> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AudioPlayerPort create(Ref ref) {
    return audioPlayerPort(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AudioPlayerPort value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AudioPlayerPort>(value),
    );
  }
}

String _$audioPlayerPortHash() => r'c1f52cd1f677bf822d3501f334e3b5ba8b2da79d';

@ProviderFor(audioSessionPort)
final audioSessionPortProvider = AudioSessionPortProvider._();

final class AudioSessionPortProvider
    extends
        $FunctionalProvider<
          AudioSessionPort,
          AudioSessionPort,
          AudioSessionPort
        >
    with $Provider<AudioSessionPort> {
  AudioSessionPortProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioSessionPortProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioSessionPortHash();

  @$internal
  @override
  $ProviderElement<AudioSessionPort> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AudioSessionPort create(Ref ref) {
    return audioSessionPort(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AudioSessionPort value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AudioSessionPort>(value),
    );
  }
}

String _$audioSessionPortHash() => r'17c2d10994d8960a23c3c17b6f9179ce676945c8';

/// Autoplay's notion of "next": by default the catalog tree walk
/// ([NextLectureFinder]). A shell overrides it to change that rule.

@ProviderFor(nextLectureResolver)
final nextLectureResolverProvider = NextLectureResolverProvider._();

/// Autoplay's notion of "next": by default the catalog tree walk
/// ([NextLectureFinder]). A shell overrides it to change that rule.

final class NextLectureResolverProvider
    extends
        $FunctionalProvider<
          NextLectureResolver,
          NextLectureResolver,
          NextLectureResolver
        >
    with $Provider<NextLectureResolver> {
  /// Autoplay's notion of "next": by default the catalog tree walk
  /// ([NextLectureFinder]). A shell overrides it to change that rule.
  NextLectureResolverProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nextLectureResolverProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nextLectureResolverHash();

  @$internal
  @override
  $ProviderElement<NextLectureResolver> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NextLectureResolver create(Ref ref) {
    return nextLectureResolver(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NextLectureResolver value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NextLectureResolver>(value),
    );
  }
}

String _$nextLectureResolverHash() =>
    r'9074c0c9a5af9d1f51dd4965569de737b29eb3f2';

@ProviderFor(PlaybackNotifier)
final playbackProvider = PlaybackNotifierProvider._();

final class PlaybackNotifierProvider
    extends $NotifierProvider<PlaybackNotifier, PlaybackState> {
  PlaybackNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playbackProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playbackNotifierHash();

  @$internal
  @override
  PlaybackNotifier create() => PlaybackNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlaybackState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlaybackState>(value),
    );
  }
}

String _$playbackNotifierHash() => r'e08b2118ba09955f84ef84a5e8de611708ea1d56';

abstract class _$PlaybackNotifier extends $Notifier<PlaybackState> {
  PlaybackState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PlaybackState, PlaybackState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PlaybackState, PlaybackState>,
              PlaybackState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(AutoplayNextNotifier)
final autoplayNextProvider = AutoplayNextNotifierProvider._();

final class AutoplayNextNotifierProvider
    extends $NotifierProvider<AutoplayNextNotifier, bool> {
  AutoplayNextNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoplayNextProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoplayNextNotifierHash();

  @$internal
  @override
  AutoplayNextNotifier create() => AutoplayNextNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$autoplayNextNotifierHash() =>
    r'286dfa6b49c1a67cb2ce0dbf925ac55de6e0a11b';

abstract class _$AutoplayNextNotifier extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
