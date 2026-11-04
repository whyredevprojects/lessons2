import 'lecture.dart';
import 'media_representation.dart';

/// The workspace's one rule for which of a lecture's representations is
/// played and downloaded.
extension LecturePlayableMedia on Lecture {
  /// The first `audio` representation, else the first representation, else
  /// null (nothing to play).
  MediaRepresentation? get playableMedia {
    for (final media in representations) {
      if (media.type == 'audio') return media;
    }
    return representations.firstOrNull;
  }
}
