// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$audioPlayerHash() => r'd99d83ca4fb39052bda5e33c58840e7db6886bee';

/// See also [audioPlayer].
@ProviderFor(audioPlayer)
final audioPlayerProvider = Provider<AudioPlayer>.internal(
  audioPlayer,
  name: r'audioPlayerProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$audioPlayerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AudioPlayerRef = ProviderRef<AudioPlayer>;
String _$playbackNotifierHash() => r'52d587a8ab4de3429aab2d32d6ebe5e31ce4847e';

/// See also [PlaybackNotifier].
@ProviderFor(PlaybackNotifier)
final playbackNotifierProvider =
    NotifierProvider<PlaybackNotifier, PlaybackState>.internal(
      PlaybackNotifier.new,
      name: r'playbackNotifierProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$playbackNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$PlaybackNotifier = Notifier<PlaybackState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
