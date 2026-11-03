import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

/// Where the text shell's book comes from: chapter text plus the published
/// alignment, transcript and outline data (the v1 format of
/// shaar-hayichud-sections).
///
/// Only classes with a published alignment take part in the text: there is
/// no other link between a class and the book.
abstract interface class TextSource {
  /// Chapter keys in reading order (`chapter_01`, ...).
  Future<List<String>> chapterKeys();

  /// A chapter's text. Throws when the chapter does not exist.
  Future<Chapter> chapter(String key);

  /// The chapter's alignment index (which classes read which lines), or null
  /// when no class is aligned to it.
  Future<ChapterAlignments?> chapterAlignments(String key);

  /// A class's transcript, or null when none is published.
  Future<Transcript?> transcript(String lectureId);

  /// A class's topic outline, or null when none is published.
  Future<Outline?> outline(String lectureId);
}
