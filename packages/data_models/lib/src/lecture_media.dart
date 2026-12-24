import 'lecture.dart';
import 'media_representation.dart';

/// The workspace's one rule for which of a lecture's representations is
/// played and downloaded.
extension LecturePlayableMedia on Lecture {
  /// The original audio: the first `audio` representation that is no
  /// [MediaRepresentation.version] of another, else the first `audio`, else
  /// the first representation, else null (nothing to play).
  MediaRepresentation? get playableMedia {
    MediaRepresentation? audio;
    for (final media in representations) {
      if (media.type != 'audio') continue;
      if (media.version == null) return media;
      audio ??= media;
    }
    return audio ?? representations.firstOrNull;
  }

  /// The audio to use for a listener who prefers [version]: that version
  /// when the lecture has it, else [playableMedia]. Null prefers the
  /// original.
  MediaRepresentation? mediaFor(String? version) {
    if (version != null) {
      for (final media in representations) {
        if (media.type == 'audio' && media.version == version) return media;
      }
    }
    return playableMedia;
  }
}
