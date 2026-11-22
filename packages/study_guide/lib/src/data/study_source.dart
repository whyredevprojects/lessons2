import '../model/study_chapter.dart';
import '../model/study_index.dart';

/// Where the study guides come from. Nothing here throws for network
/// reasons: what can't be read (offline with nothing cached, a 404, a file
/// that doesn't parse) reads as absent, which the reader shows as "no
/// guide".
abstract interface class StudySource {
  /// The index of the published guides, or null when it can't be read.
  Future<StudyIndex?> index();

  /// The guide at [file] (an index entry's file, relative to the index), or
  /// null when it can't be read.
  Future<StudyChapter?> chapter(String file);
}

/// [StudySource] over files held in memory (tests, demos), by path.
class MemoryStudySource implements StudySource {
  MemoryStudySource(this.files);

  /// JSON bodies by path (`index.json`, `<series>/<chapter>.json`).
  final Map<String, String> files;

  /// Paths asked for, in order.
  final requests = <String>[];

  T? _parse<T>(String path, T Function(String) parse) {
    requests.add(path);
    final body = files[path];
    if (body == null) return null;
    try {
      return parse(body);
    } on FormatException {
      return null;
    }
  }

  @override
  Future<StudyIndex?> index() async => _parse('index.json', StudyIndex.parse);

  @override
  Future<StudyChapter?> chapter(String file) async =>
      _parse(file, StudyChapter.parse);
}
