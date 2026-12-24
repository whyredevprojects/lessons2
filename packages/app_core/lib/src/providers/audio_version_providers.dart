import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app_settings_provider.dart';

part 'audio_version_providers.g.dart';

/// A second version of its classes' audio an app offers beside the original
/// (the sound cleaned up, say), with the words for it.
final class AlternateAudio {
  const AlternateAudio({
    required this.id,
    required this.title,
    required this.description,
    required this.offer,
    required this.active,
  });

  /// The [MediaRepresentation.version] of the files. Stored on the device
  /// (the listener's choice, and each download): never rename one.
  final String id;

  /// Its switch in Settings, and the line under it.
  final String title;
  final String description;

  /// On a class that has it, while the original is chosen: "A version with
  /// … is also available".
  final String offer;

  /// On a class that has it, while it is chosen: "Playing the version with …".
  final String active;
}

/// The app's [AlternateAudio]. Null by default: only originals play, and
/// nothing asks. An app whose catalog carries one overrides this.
@Riverpod(keepAlive: true)
AlternateAudio? alternateAudio(Ref ref) => null;

/// The version the listener prefers, for every class that has it; null is
/// the original. Playback and downloads both pick their file by it
/// (`Lecture.mediaFor`).
@Riverpod(keepAlive: true)
String? preferredAudioVersion(Ref ref) {
  final alternate = ref.watch(alternateAudioProvider);
  final saved = ref.watch(appSettingsProvider.select((s) => s.audioVersion));
  return alternate?.id == saved ? saved : null;
}
