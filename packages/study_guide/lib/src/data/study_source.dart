import '../model/study_model.dart';

/// Where the study guides come from. Nothing here throws for network
/// reasons: what can't be read (offline with nothing cached, a 404, a file
/// that doesn't parse) reads as absent, which the reader shows as "no
/// guide".
abstract interface class StudySource {
  /// The index of the series whose teacher allowed publication, or null
  /// when it can't be read.
  Future<StudyIndex?> index();

  /// The index of the advanced series, which the reader shows only once
  /// unlocked; null when it can't be read or isn't published.
  Future<StudyIndex?> advancedIndex();

  /// The guide at [file] (an index entry's file, relative to the index), or
  /// null when it can't be read.
  Future<StudyGuide?> chapter(String file);
}

/// A [StudySource] for a library of many books, where finding every guide
/// there is up front would mean reading every book: the index is asked for
/// a chapter at a time. No advanced series.
abstract class LibraryStudySource implements StudySource {
  const LibraryStudySource();

  /// The guides of chapter [chapterKey], the one to show when neither the
  /// class in the player nor the reader's teacher settles it first
  /// (`StudyGuidePlugin.anyTeacher`), and a teacher's best first.
  Future<StudyIndex?> indexOf(String chapterKey);

  /// What must be said above the guide at [file] about where it comes from,
  /// by class; empty for nothing.
  Future<Map<String, String>> notices(String file) async => const {};

  @override
  Future<StudyIndex?> index() async => const StudyIndex(series: []);

  @override
  Future<StudyIndex?> advancedIndex() async => const StudyIndex(series: []);
}

/// [StudySource] over files held in memory (tests, demos), by path.
class MemoryStudySource implements StudySource {
  MemoryStudySource(this.files);

  /// JSON bodies by path (`study/index.json`, `study/index-advanced.json`,
  /// `study/<series>/<chapter>.json`).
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
  Future<StudyIndex?> index() async =>
      _parse('study/index.json', parseStudyIndex);

  @override
  Future<StudyIndex?> advancedIndex() async =>
      _parse('study/index-advanced.json', parseStudyIndex);

  @override
  Future<StudyGuide?> chapter(String file) async =>
      _parse(file, parseStudyGuide);
}
