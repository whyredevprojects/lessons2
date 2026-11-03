/// A topic of a class: where in the recording it starts.
final class LectureTopic {
  const LectureTopic({required this.title, required this.start});

  final String title;
  final Duration start;
}

/// A class's topics in time order, with an optional note to show with them
/// (e.g. that they were generated automatically).
final class LectureTopics {
  const LectureTopics(this.topics, {this.note});

  final List<LectureTopic> topics;
  final String? note;

  /// Index of the topic under way at [position] (the last one started), or
  /// null before the first.
  int? indexAt(Duration position) {
    int? found;
    for (var i = 0; i < topics.length; i++) {
      if (topics[i].start <= position) {
        found = i;
      } else {
        break;
      }
    }
    return found;
  }
}

/// Where an app's class topics come from. Optional: an app without topics
/// supplies none, and the player shows nothing extra.
abstract interface class LectureTopicsSource {
  /// The topics of [lectureId], or null when it has none. Should not throw
  /// for network reasons.
  Future<LectureTopics?> topicsFor(String lectureId);
}
