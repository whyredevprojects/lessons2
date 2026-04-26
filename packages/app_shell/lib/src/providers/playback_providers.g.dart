// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether finishing a lecture should automatically load the next sibling
/// (and walk one level up if needed). Session-only — resets to `false` each
/// app launch.

@ProviderFor(AutoPlayNext)
final autoPlayNextProvider = AutoPlayNextProvider._();

/// Whether finishing a lecture should automatically load the next sibling
/// (and walk one level up if needed). Session-only — resets to `false` each
/// app launch.
final class AutoPlayNextProvider extends $NotifierProvider<AutoPlayNext, bool> {
  /// Whether finishing a lecture should automatically load the next sibling
  /// (and walk one level up if needed). Session-only — resets to `false` each
  /// app launch.
  AutoPlayNextProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoPlayNextProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoPlayNextHash();

  @$internal
  @override
  AutoPlayNext create() => AutoPlayNext();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$autoPlayNextHash() => r'31c1b853dacfcc52122a7f644fa417258c6de1fb';

/// Whether finishing a lecture should automatically load the next sibling
/// (and walk one level up if needed). Session-only — resets to `false` each
/// app launch.

abstract class _$AutoPlayNext extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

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

String _$audioSessionPortHash() => r'cce7c902658e351392e1d5ad094d50144d789dc3';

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

String _$playbackNotifierHash() => r'b3b0c54ad1c24cd8f45dc1943c690904e4e0dee1';

abstract class _$PlaybackNotifier extends $Notifier<PlaybackState> {
  PlaybackState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<PlaybackState, PlaybackState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PlaybackState, PlaybackState>,
              PlaybackState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
