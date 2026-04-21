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

String _$playbackPositionHash() => r'0000000000000000000000000000000000000000';

final class PlaybackPositionFamily extends $Family
    with
        $FunctionalFamilyOverride<Stream<PlaybackPositionItem?>, String> {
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
