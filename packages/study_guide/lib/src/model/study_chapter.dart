import 'dart:convert';

import 'inline_markdown.dart';
import 'json_read.dart';

/// One series' study guide of one chapter, as exported for the app
/// (`/data/study-beta/<series>/<chapter>.json`): sections of passages (runs
/// of the chapter's lines), each with its translation phrase by phrase and
/// the blocks of the class's teaching, each anchored to its stretch of the
/// recording.
///
/// Hand-written and lenient, covering only what the app uses: unknown keys
/// are ignored, an entry missing what it needs is left out, and a field of
/// the wrong type reads as absent. Only the shape is strict (an object, of
/// schema version 1).
final class StudyChapter {
  StudyChapter({
    required this.series,
    required this.chapter,
    required this.title,
    this.status,
    this.stale = false,
    this.provenance,
    this.overview,
    this.overviewAudio = const [],
    required this.sections,
  }) : blocks = List.unmodifiable([
         for (final s in sections)
           for (final p in s.passages) ...p.blocks,
       ]);

  /// [body] parsed ([StudyChapter.fromJson]); a [FormatException] when it
  /// is not JSON, not an object, or of another schema version.
  factory StudyChapter.parse(String body) =>
      StudyChapter.fromJson(jsonDecode(body));

  factory StudyChapter.fromJson(Object? json) {
    final map = topLevel(json, 'study chapter');
    return StudyChapter(
      series: asString(map['series']) ?? '',
      chapter: asString(map['chapter']) ?? '',
      title: asString(map['title']) ?? '',
      status: asText(map['status']),
      stale: map['stale'] == true,
      provenance: asText(asMap(map['provenance'])?['method']),
      overview: _prose(map['overview']),
      overviewAudio: [
        for (final a in asList(map['overviewAudio']))
          if (BlockAudio.fromJson(a) case final audio?) audio,
      ],
      sections: [
        for (final s in asList(map['sections']))
          if (StudySection.fromJson(s) case final section?) section,
      ],
    );
  }

  /// The study series id.
  final String series;

  /// The chapter key (`chapter_09`).
  final String chapter;
  final String title;

  /// `draft`, `edited` or `reviewed`, as written.
  final String? status;

  /// The chapter's text changed since the guide was written (the export
  /// still publishes it; some phrases may no longer match their lines).
  final bool stale;

  /// How the guide was written (`generated`: drafted from the classes by a
  /// model), as the export says; null when not said.
  final String? provenance;

  final InlineText? overview;

  /// Where the class sums the chapter up (the overview's play buttons), in
  /// the order the guide gives them.
  final List<BlockAudio> overviewAudio;
  final List<StudySection> sections;

  /// Every block, in document order: what a block index counts.
  final List<StudyBlock> blocks;
}

InlineText? _prose(Object? v) => switch (asText(v)) {
  final s? => InlineText(s),
  null => null,
};

/// A concept of the chapter: a heading, its summary ("In short") and its
/// passages.
final class StudySection {
  const StudySection({
    required this.title,
    this.summary,
    required this.passages,
  });

  static StudySection? fromJson(Object? json) {
    final map = asMap(json);
    if (map == null) return null;
    return StudySection(
      title: asString(map['title']) ?? '',
      summary: _prose(map['summary']),
      passages: [
        for (final p in asList(map['passages']))
          if (StudyPassage.fromJson(p) case final passage?) passage,
      ],
    );
  }

  final String title;
  final InlineText? summary;
  final List<StudyPassage> passages;
}

/// Why a passage has no blocks.
enum PassageSkip {
  /// The series has no class on these lines.
  noRecording,

  /// The class reads and translates them and says nothing more.
  readOnly,
}

/// Consecutive lines of the chapter taught together: their translation and
/// the blocks that explain them.
final class StudyPassage {
  const StudyPassage({
    required this.lines,
    this.phrases = const [],
    this.blocks = const [],
    this.skip,
  });

  /// Null without any lines.
  static StudyPassage? fromJson(Object? json) {
    final map = asMap(json);
    final lines = asStrings(map?['lines']);
    if (map == null || lines.isEmpty) return null;
    return StudyPassage(
      lines: lines,
      phrases: [
        for (final p in asList(map['phrases']))
          if (StudyPhrase.fromJson(p) case final phrase?) phrase,
      ],
      blocks: [
        for (final b in asList(map['blocks']))
          if (StudyBlock.fromJson(b) case final block?) block,
      ],
      skip: switch (asString(asMap(map['skip'])?['reason'])) {
        'no-recording' => PassageSkip.noRecording,
        'read-only' => PassageSkip.readOnly,
        _ => null,
      },
    );
  }

  /// Line ids, in document order.
  final List<String> lines;
  final List<StudyPhrase> phrases;
  final List<StudyBlock> blocks;
  final PassageSkip? skip;
}

/// A phrase of the passage's Hebrew with the teacher's English, where he
/// gives one in the class, and the lines it overlaps (computed by the
/// export).
final class StudyPhrase {
  const StudyPhrase({
    required this.he,
    this.en,
    this.audio,
    this.lines = const [],
  });

  /// Null without its Hebrew. The export flattens the phrase's audio into
  /// `lecture`, `start` and `end` on the phrase.
  static StudyPhrase? fromJson(Object? json) {
    final map = asMap(json);
    final he = asText(map?['he']);
    if (map == null || he == null) return null;
    return StudyPhrase(
      he: he,
      en: _prose(map['en']),
      audio: BlockAudio.fromJson(map),
      lines: asStrings(map['lines']),
    );
  }

  final String he;

  /// The teacher's English for the phrase; null where he reads it without
  /// translating (the row is the Hebrew alone).
  final InlineText? en;

  /// Where in the class he gives [en]; null when not said.
  final BlockAudio? audio;
  final List<String> lines;
}

/// What a block is, which decides how it is drawn.
enum BlockKind {
  explanation,
  mashal,
  keyPoint,
  question,
  story,
  avodah,
  aside,
  digression,
  recap;

  /// [name]'s kind; an unknown kind reads as plain [explanation].
  static BlockKind parse(String? name) =>
      values.firstWhere((k) => k.name == name, orElse: () => explanation);
}

/// Who raised a question block's question.
enum AskedBy { student, teacher }

/// One thought of the class, written from a stretch of the recording.
final class StudyBlock {
  const StudyBlock({
    required this.kind,
    required this.text,
    this.title,
    this.question,
    this.askedBy,
    this.join = false,
    this.audio = const [],
    this.outOfPlace,
    this.sensitivity,
  });

  /// Null without its text.
  static StudyBlock? fromJson(Object? json) {
    final map = asMap(json);
    final text = _prose(map?['text']);
    if (map == null || text == null) return null;
    return StudyBlock(
      kind: BlockKind.parse(asString(map['kind'])),
      text: text,
      title: asText(map['title']),
      question: _prose(map['question']),
      askedBy: switch (asString(map['askedBy'])) {
        'student' => AskedBy.student,
        'teacher' => AskedBy.teacher,
        _ => null,
      },
      join: map['join'] == true,
      audio: [
        for (final a in asList(map['audio']))
          if (BlockAudio.fromJson(a) case final audio?) audio,
      ],
      outOfPlace: asText(map['outOfPlace']),
      sensitivity: Sensitivity.fromJson(map['sensitivity']),
    );
  }

  final BlockKind kind;
  final InlineText text;
  final String? title;

  /// For a [BlockKind.question]: the question; [text] is its answer.
  final InlineText? question;
  final AskedBy? askedBy;

  /// Runs on in the previous block's paragraph (a presentation hint).
  final bool join;

  /// Where it is said: the first entry is the main one (its play button).
  final List<BlockAudio> audio;

  /// Why the main audio is far from where the class reads the passage.
  final String? outOfPlace;

  /// Kept for a public edition; the beta shows the text as written.
  final Sensitivity? sensitivity;

  /// The main stretch of the recording, or null.
  BlockAudio? get main => audio.firstOrNull;
}

/// A stretch of a class's recording, in seconds.
final class BlockAudio {
  const BlockAudio({required this.lecture, this.start, this.end});

  /// Null without a lecture.
  static BlockAudio? fromJson(Object? json) {
    final map = asMap(json);
    final lecture = asText(map?['lecture']);
    if (map == null || lecture == null) return null;
    return BlockAudio(
      lecture: lecture,
      start: asNum(map['start']),
      end: asNum(map['end']),
    );
  }

  /// Catalog lecture id.
  final String lecture;

  /// Null when not known: no play button then, and never current.
  final double? start;
  final double? end;
}

/// A block a public edition would replace or leave out, and why. Not shown
/// to listeners.
final class Sensitivity {
  const Sensitivity({
    this.categories = const [],
    this.reason,
    required this.omit,
    this.publishable,
    this.publishableTitle,
  });

  static Sensitivity? fromJson(Object? json) {
    final map = asMap(json);
    if (map == null) return null;
    return Sensitivity(
      categories: asStrings(map['categories']),
      reason: asText(map['reason']),
      omit: map['action'] == 'omit',
      publishable: _prose(map['publishable']),
      publishableTitle: asText(map['publishableTitle']),
    );
  }

  final List<String> categories;
  final String? reason;

  /// Left out of a public edition (else [publishable] replaces the text).
  final bool omit;
  final InlineText? publishable;
  final String? publishableTitle;
}
