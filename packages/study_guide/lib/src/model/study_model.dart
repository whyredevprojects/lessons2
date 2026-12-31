/// The study guides' data: the published v1 study models from
/// `shaar_hayichud_data` (generated from the sections repo's
/// `schema/v1/study*.schema.json`), which the public edition is written in, and
/// the few things the app derives from them.
///
/// The models are strict: a file that doesn't match the schema the package
/// was generated from (a new field value, say) is a [FormatException], read
/// as "no guide" until the app takes a release of the package that knows it.
library;

import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import 'inline_markdown.dart';

export 'package:shaar_hayichud_data/shaar_hayichud_data.dart'
    show
        StudyGuide,
        StudyGuideAudio,
        StudyGuideBlock,
        StudyGuideBlockAskedBy,
        StudyGuideBlockKind,
        StudyGuidePassage,
        StudyGuidePassageSkip,
        StudyGuidePassageSkipReason,
        StudyGuidePhrase,
        StudyGuideProvenance,
        StudyGuideProvenanceMethod,
        StudyGuideSection,
        StudyGuideStatus,
        StudyIndex,
        StudyIndexChapter,
        StudyIndexChapterStatus,
        StudyIndexLecture,
        StudyIndexSeries,
        parseStudyGuide,
        parseStudyIndex;

final _blocks = Expando<List<StudyGuideBlock>>('blocks');

extension StudyGuideReading on StudyGuide {
  /// Every block, in document order: what a block index counts.
  List<StudyGuideBlock> get blocks => _blocks[this] ??= List.unmodifiable([
    for (final s in sections)
      for (final p in s.passages) ...p.blocks,
  ]);

  /// Where the class sums the chapter up, in the order the guide gives them.
  List<StudyGuideAudio> get overviewAudios => overviewAudio ?? const [];

  /// The chapter's text changed since the guide was written.
  bool get isStale => stale ?? false;

  InlineText get overviewText => InlineText.of(overview);

  /// Whether it translates any of the text.
  bool get hasTranslation =>
      sections.any((s) => s.passages.any((p) => p.hasTranslation));
}

extension StudyGuideSectionReading on StudyGuideSection {
  InlineText get summaryText => InlineText.of(summary);
}

extension StudyGuidePassageReading on StudyGuidePassage {
  List<StudyGuidePhrase> get phraseList => phrases ?? const [];

  /// Whether any of its phrases has the teacher's English. A passage he
  /// reads without translating (its phrases Hebrew only) has no
  /// translation to show.
  bool get hasTranslation => phraseList.any((p) => p.hasTranslation);

  /// Why it has no blocks, or null.
  StudyGuidePassageSkipReason? get skipReason => skip?.reason;
}

extension StudyGuidePhraseReading on StudyGuidePhrase {
  /// The teacher's English; null where he reads it without translating.
  InlineText? get enText => switch (en) {
    final s? when s.trim().isNotEmpty => InlineText.of(s),
    _ => null,
  };

  /// Whether it has the teacher's English ([enText]).
  bool get hasTranslation => en?.trim().isNotEmpty ?? false;

  /// Where in the class he gives [en] (the export flattens it onto the
  /// phrase); null when not said.
  StudyGuideAudio? get audio => switch (lecture) {
    final l? => StudyGuideAudio(lecture: l, start: start, end: end),
    null => null,
  };
}

extension StudyGuideBlockReading on StudyGuideBlock {
  InlineText get textInline => InlineText.of(text);

  /// For a question: the question ([text] is its answer).
  InlineText? get questionText => switch (question) {
    final s? => InlineText.of(s),
    null => null,
  };

  /// Runs on in the previous block's paragraph (a presentation hint).
  bool get joins => join ?? false;

  /// The main stretch of the recording (its play button), or null.
  StudyGuideAudio? get main => audio.firstOrNull;
}

extension StudyIndexReading on StudyIndex {
  /// The guides of chapter [chapterKey], one per series that has one, in
  /// the index's order.
  List<StudyGuideRef> guidesOf(String chapterKey) => [
    for (final s in series)
      for (final c in s.chapters)
        if (c.chapter == chapterKey) StudyGuideRef(s, c),
  ];
}

extension StudyIndexChapterReading on StudyIndexChapter {
  /// [lectureId]'s place in [lectures], or null when it isn't one.
  int? lectureIndex(String lectureId) {
    final i = lectures.indexWhere((l) => l.id == lectureId);
    return i < 0 ? null : i;
  }
}

/// A series' guide of a chapter: what the index says about it.
final class StudyGuideRef {
  const StudyGuideRef(this.series, this.entry);

  final StudyIndexSeries series;
  final StudyIndexChapter entry;

  String get chapterKey => entry.chapter;

  @override
  bool operator ==(Object other) =>
      other is StudyGuideRef &&
      other.series.id == series.id &&
      other.entry.chapter == entry.chapter &&
      other.entry.path == entry.path;

  @override
  int get hashCode => Object.hash(series.id, entry.chapter, entry.path);

  @override
  String toString() => 'StudyGuideRef(${series.id}, $chapterKey)';
}
