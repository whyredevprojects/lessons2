import 'package:l10n/l10n.dart';

import '../model/study_model.dart';
import 'audio_anchors.dart';

/// The kinds of block the contents list by their titles: the cards the
/// class tells (meshalim, stories, digressions), the guide's second level
/// under its sections.
const contentsKinds = {
  StudyGuideBlockKind.mashal,
  StudyGuideBlockKind.story,
  StudyGuideBlockKind.digression,
};

/// A titled mashal, story or digression of the contents: the run of
/// [blocks] (indexes into the guide's blocks, in order) that tell it.
final class GuideContentsEntry {
  const GuideContentsEntry({
    required this.section,
    required this.kind,
    required this.title,
    required this.blocks,
    this.start,
  });

  /// Its section's index.
  final int section;
  final StudyGuideBlockKind kind;
  final String title;

  /// Never empty; the first is where it starts.
  final List<int> blocks;

  /// Where the class starts telling it: its first block's main audio, or
  /// null without a start (no play button then).
  final StudyGuideAudio? start;

  int get firstBlock => blocks.first;
}

/// A section of the contents: its title, where it starts in the classes
/// ([sectionStart]) and its titled meshalim, stories and digressions.
final class GuideContentsSection {
  const GuideContentsSection({
    required this.section,
    required this.title,
    required this.entries,
    this.start,
  });

  final int section;
  final String title;
  final StudyGuideAudio? start;
  final List<GuideContentsEntry> entries;
}

/// A row of the contents: section [section]'s own row (entry null), or
/// its entry [entry] (an index into its entries). Equal by value.
typedef GuideContentsRow = ({int section, int? entry});

/// The guide's contents: one row per section, in order, with its titled
/// meshalim, stories and digressions under it, each with where it starts
/// in the classes.
///
/// A long mashal (or story, or digression) is often cut into consecutive
/// blocks of the same kind and title: they are one entry, whatever
/// untitled blocks lie between, though never across sections. A block of
/// the same kind and another title starts an entry of its own, even when
/// it runs on in the previous block's paragraph (`join`): it is another
/// mashal. An untitled one that runs on continues the entry before it; an
/// untitled one that doesn't, and every other kind, isn't listed.
final class GuideContents {
  GuideContents._(this.sections, this.lectures, this._rowOfBlock);

  /// [guide]'s contents; [lectures] orders its classes (the index's list
  /// for the chapter), for the sections' starts and the "Class 2" of the
  /// play buttons.
  factory GuideContents.of(StudyGuide guide, List<String> lectures) {
    final sections = <GuideContentsSection>[];
    final rowOfBlock = <int, GuideContentsRow>{};
    var block = 0;
    for (final (s, section) in guide.sections.indexed) {
      final entries = <GuideContentsEntry>[];
      // The entry being told and its blocks so far.
      ({
        StudyGuideBlockKind kind,
        String title,
        List<int> blocks,
        StudyGuideAudio? start,
      })?
      open;
      void close() {
        if (open case final o?) {
          entries.add(
            GuideContentsEntry(
              section: s,
              kind: o.kind,
              title: o.title,
              blocks: List.unmodifiable(o.blocks),
              start: o.start,
            ),
          );
        }
        open = null;
      }

      for (final passage in section.passages) {
        for (final b in passage.blocks) {
          final i = block++;
          rowOfBlock[i] = (section: s, entry: null);
          if (!contentsKinds.contains(b.kind)) continue;
          final title = b.title?.trim() ?? '';
          final o = open;
          final continues =
              o != null &&
              o.kind == b.kind &&
              (title.isEmpty ? b.joins : title == o.title);
          if (continues) {
            o.blocks.add(i);
          } else if (title.isNotEmpty) {
            close();
            open = (kind: b.kind, title: title, blocks: [i], start: b.main);
          } else {
            continue;
          }
          rowOfBlock[i] = (section: s, entry: entries.length);
        }
      }
      close();
      sections.add(
        GuideContentsSection(
          section: s,
          title: section.title,
          start: sectionStart(section, lectures),
          entries: List.unmodifiable(entries),
        ),
      );
    }
    return GuideContents._(
      List.unmodifiable(sections),
      List.unmodifiable(lectures),
      rowOfBlock,
    );
  }

  final List<GuideContentsSection> sections;

  /// The guide's classes, in class order.
  final List<String> lectures;
  final Map<int, GuideContentsRow> _rowOfBlock;

  bool get isEmpty => sections.isEmpty;

  /// How many rows the contents have (sections and entries).
  int get rowCount => sections.fold(0, (n, s) => n + 1 + s.entries.length);

  /// The entry of [row], or null for a section's own row.
  GuideContentsEntry? entryOf(GuideContentsRow row) => switch (row.entry) {
    final e? => sections[row.section].entries[e],
    null => null,
  };

  /// Where [row] starts in the classes.
  StudyGuideAudio? startOf(GuideContentsRow row) =>
      entryOf(row)?.start ??
      (row.entry == null ? sections[row.section].start : null);

  /// The row block [block] is in: the entry that tells it, else its
  /// section's row; null for no block, or one the guide hasn't.
  GuideContentsRow? rowAt(int? block) =>
      block == null ? null : _rowOfBlock[block];

  /// Class [lecture]'s number among the guide's (1 for the first); a class
  /// they leave out comes after them.
  int ordinalOf(String lecture) {
    final i = lectures.indexOf(lecture);
    return i >= 0 ? i + 1 : lectures.length + 1;
  }

  /// The text of a play button from [start]: "Class 2 · 14:05" in a guide
  /// of more than one class, else "14:05". Null without a start.
  String? pillText(AppLocalizations words, StudyGuideAudio? start) {
    final at = start?.start;
    if (start == null || at == null) return null;
    return lectures.length > 1
        ? words.classOrdinalAt(ordinalOf(start.lecture), clockTime(at))
        : clockTime(at);
  }
}
