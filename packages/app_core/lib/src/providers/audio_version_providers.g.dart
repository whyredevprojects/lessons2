// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_version_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's [AlternateAudio]. Null by default: only originals play, and
/// nothing asks. An app whose catalog carries one overrides this.

@ProviderFor(alternateAudio)
final alternateAudioProvider = AlternateAudioProvider._();

/// The app's [AlternateAudio]. Null by default: only originals play, and
/// nothing asks. An app whose catalog carries one overrides this.

final class AlternateAudioProvider
    extends
        $FunctionalProvider<AlternateAudio?, AlternateAudio?, AlternateAudio?>
    with $Provider<AlternateAudio?> {
  /// The app's [AlternateAudio]. Null by default: only originals play, and
  /// nothing asks. An app whose catalog carries one overrides this.
  AlternateAudioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'alternateAudioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$alternateAudioHash();

  @$internal
  @override
  $ProviderElement<AlternateAudio?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AlternateAudio? create(Ref ref) {
    return alternateAudio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AlternateAudio? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AlternateAudio?>(value),
    );
  }
}

String _$alternateAudioHash() => r'5d9cafda94d41dc02bac0c9d66e09b303b6b3f90';

/// The version the listener prefers, for every class that has it; null is
/// the original. Playback and downloads both pick their file by it
/// (`Lecture.mediaFor`).

@ProviderFor(preferredAudioVersion)
final preferredAudioVersionProvider = PreferredAudioVersionProvider._();

/// The version the listener prefers, for every class that has it; null is
/// the original. Playback and downloads both pick their file by it
/// (`Lecture.mediaFor`).

final class PreferredAudioVersionProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The version the listener prefers, for every class that has it; null is
  /// the original. Playback and downloads both pick their file by it
  /// (`Lecture.mediaFor`).
  PreferredAudioVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preferredAudioVersionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$preferredAudioVersionHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return preferredAudioVersion(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$preferredAudioVersionHash() =>
    r'02ac6e830b21adf3b355336cdc73a942d5444921';
