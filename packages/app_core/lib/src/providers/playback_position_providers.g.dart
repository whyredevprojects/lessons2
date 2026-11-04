// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback_position_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(playbackPosition)
final playbackPositionProvider = PlaybackPositionFamily._();

final class PlaybackPositionProvider
    extends
        $FunctionalProvider<
          AsyncValue<PlaybackPositionItem?>,
          PlaybackPositionItem?,
          Stream<PlaybackPositionItem?>
        >
    with
        $FutureModifier<PlaybackPositionItem?>,
        $StreamProvider<PlaybackPositionItem?> {
  PlaybackPositionProvider._({
    required PlaybackPositionFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'playbackPositionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$playbackPositionHash();

  @override
  String toString() {
    return r'playbackPositionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<PlaybackPositionItem?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<PlaybackPositionItem?> create(Ref ref) {
    final argument = this.argument as String;
    return playbackPosition(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PlaybackPositionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$playbackPositionHash() => r'dd32b84feb09aa30f6b3c14d7121a182a1805533';

final class PlaybackPositionFamily extends $Family
    with $FunctionalFamilyOverride<Stream<PlaybackPositionItem?>, String> {
  PlaybackPositionFamily._()
    : super(
        retry: null,
        name: r'playbackPositionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PlaybackPositionProvider call(String lectureId) =>
      PlaybackPositionProvider._(argument: lectureId, from: this);

  @override
  String toString() => r'playbackPositionProvider';
}

/// Edits the saved position of a class that is not loaded, without touching
/// the player (a loaded class is moved through `PlaybackNotifier`).

@ProviderFor(savedPositions)
final savedPositionsProvider = SavedPositionsProvider._();

/// Edits the saved position of a class that is not loaded, without touching
/// the player (a loaded class is moved through `PlaybackNotifier`).

final class SavedPositionsProvider
    extends $FunctionalProvider<SavedPositions, SavedPositions, SavedPositions>
    with $Provider<SavedPositions> {
  /// Edits the saved position of a class that is not loaded, without touching
  /// the player (a loaded class is moved through `PlaybackNotifier`).
  SavedPositionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savedPositionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savedPositionsHash();

  @$internal
  @override
  $ProviderElement<SavedPositions> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SavedPositions create(Ref ref) {
    return savedPositions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SavedPositions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SavedPositions>(value),
    );
  }
}

String _$savedPositionsHash() => r'd343b8c08c9e2cf67d432c541cfdf5e72f3e7979';
