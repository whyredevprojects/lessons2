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

String _$playbackNotifierHash() => r'2797b4d60e4505bc4e09f2c5100e913f41f6995f';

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

@ProviderFor(AutoplayNextNotifier)
final autoplayNextProvider = AutoplayNextNotifierProvider._();

final class AutoplayNextNotifierProvider
    extends $StreamNotifierProvider<AutoplayNextNotifier, bool> {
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
}

String _$autoplayNextNotifierHash() =>
    r'7de60281220ebf41fb5772f20512f64d4e3f174a';

abstract class _$AutoplayNextNotifier extends $StreamNotifier<bool> {
  Stream<bool> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
