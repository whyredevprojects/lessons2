import 'package:app_shell/app_shell.dart' show interfaceWordsProvider;
import 'package:class_notes/class_notes.dart' show ClassNotesPlugin;
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_guide/study_guide.dart';
import 'package:text_shell/text_shell_plugin.dart';

import 'emunas_library.dart' show mashgiachName;
import 'tanya_alignments.dart';
import 'tanya_chapters.dart';

/// The study guide of each chapter of the Tanya, put together from the notes
/// of the classes that learn it: each class's write-up in the order it is
/// said, with its questions and what to take from it, beside the lines being
/// read at the time.
///
/// The classes are explained, the text isn't translated: the notes have no
/// translation of it.
class TanyaStudyGuides {
  TanyaStudyGuides(this._catalog, this._timings, {required this.loadNotes}) {
    final opens = tanyaChapters(_catalog);
    for (final (:area, :series) in tanyaSeries(_catalog)) {
      final chapters = <String, List<_ClassPart>>{};
      for (final c in series.classes.where((c) => c.hasNotes)) {
        final parts = _partsOf(c, opens[c.id]);
        for (final part in parts) {
          (chapters[part.chapterKey] ??= []).add(part);
        }
      }
      _series[series.id] = (language: area.id, chapters: chapters);
    }
  }

  final EmunasCatalog _catalog;
  final TanyaTimings _timings;
  final Future<ClassNotes> Function(String classId) loadNotes;

  final _series =
      <String, ({String language, Map<String, List<_ClassPart>> chapters})>{};

  /// How many readings in a row make a chapter one the class learns; fewer is
  /// a line quoted on the way.
  static const _learns = 3;

  /// The parts of class [c] by the chapter it is learning, in the order
  /// heard; for a class without timings, by where the timings say it starts
  /// each, else all of it on the chapter it [opens].
  List<_ClassPart> _partsOf(EmunasClass c, String? opens) {
    final readings = _timings.classes[c.id] ?? const <TanyaReading>[];
    final runs = <List<TanyaReading>>[];
    for (final r in readings) {
      if (runs.lastOrNull?.last.chapter == r.chapter) {
        runs.last.add(r);
      } else {
        runs.add([r]);
      }
    }
    final starts = <({String key, Duration start})>[];
    for (final run in runs.where((run) => run.length >= _learns)) {
      final key = TanyaChapters.keys[run.first.chapter];
      if (starts.lastOrNull?.key == key) continue;
      starts.add((
        key: key,
        // What comes before the first reading leads up to it.
        start: starts.isEmpty ? Duration.zero : run.first.start,
      ));
    }
    if (starts.isEmpty) {
      for (final s in _timings.starts[c.id] ?? const <TanyaChapterStart>[]) {
        starts.add((
          key: TanyaChapters.keys[s.chapter],
          start: starts.isEmpty ? Duration.zero : s.start,
        ));
      }
    }
    if (starts.isEmpty) {
      if (opens == null) return const [];
      starts.add((key: opens, start: Duration.zero));
    }
    return [
      for (final (i, (:key, :start)) in starts.indexed)
        _ClassPart(
          classId: c.id,
          chapterKey: key,
          start: start,
          end: i + 1 < starts.length ? starts[i + 1].start : c.duration,
          continuesIn: i + 1 < starts.length ? starts[i + 1].key : null,
          readings: [
            for (final r in readings)
              if (TanyaChapters.keys[r.chapter] == key) r,
          ],
        ),
    ];
  }

  /// Whether [seriesId] has a guide of [chapterKey].
  bool has(String seriesId, String chapterKey) =>
      _series[seriesId]?.chapters.containsKey(chapterKey) ?? false;

  StudyIndex _index(AppLocalizations words) => StudyIndex(
    series: [
      for (final MapEntry(key: id, value: series) in _series.entries)
        StudyIndexSeries(
          id: id,
          catalogSeriesId: id,
          teacher: mashgiachName(words),
          title: words.pick(en: 'Tanya', he: 'תניא'),
          chapters: [
            for (final key in TanyaChapters.keys)
              if (series.chapters[key] case final parts?)
                StudyIndexChapter(
                  chapter: key,
                  path: '$id/$key',
                  status: StudyIndexChapterStatus.draft,
                  lectures: [
                    for (final p in parts)
                      StudyIndexLecture(
                        id: p.classId,
                        start: _seconds(p.start),
                        end: _seconds(p.end),
                        continuesIn: p.continuesIn,
                      ),
                  ],
                ),
          ],
        ),
    ],
  );

  /// The guides, titled in [words], each series' in the language [languageOf] gives for it, by
  /// the series' own language.
  StudySource source({
    required String Function(String own) languageOf,
    required AppLocalizations words,
  }) => _TanyaStudySource(this, languageOf, words);

  Future<StudyGuide?> _guide(
    String path,
    String Function(String own) languageOf,
    AppLocalizations words,
  ) async {
    final [id, key] = path.split('/');
    final series = _series[id];
    final parts = series?.chapters[key];
    if (series == null || parts == null) return null;
    final language = _catalog.language(languageOf(series.language));
    final notes = await Future.wait([
      for (final p in parts) loadNotes(p.classId),
    ]);
    return StudyGuide(
      series: id,
      chapter: key,
      title: TanyaChapters.name(key, words),
      status: StudyGuideStatus.draft,
      provenance: const StudyGuideProvenance(
        method: StudyGuideProvenanceMethod.generated,
      ),
      overview: [for (final n in notes) n.abstract.pick(language).value]
          .join('\n\n'),
      sections: [
        for (final (i, part) in parts.indexed)
          ...part.sections(notes[i], language),
      ],
    );
  }
}

class _TanyaStudySource implements StudySource {
  _TanyaStudySource(this._guides, this._languageOf, this._words);

  final TanyaStudyGuides _guides;
  final String Function(String own) _languageOf;
  final AppLocalizations _words;

  @override
  Future<StudyIndex?> index() async => _guides._index(_words);

  @override
  Future<StudyGuide?> chapter(String file) =>
      _guides._guide(file, _languageOf, _words);
}

/// What one class says on one chapter: from [start] to [end], while it reads
/// [readings] of it (none for a class without timings).
final class _ClassPart {
  const _ClassPart({
    required this.classId,
    required this.chapterKey,
    required this.start,
    required this.end,
    required this.continuesIn,
    required this.readings,
  });

  final String classId;
  final String chapterKey;
  final Duration start;
  final Duration end;
  final String? continuesIn;
  final List<TanyaReading> readings;

  bool _has(Duration at) => at >= start && (continuesIn == null || at < end);

  /// A section for each part of the write-up said here.
  List<StudyGuideSection> sections(ClassNotes notes, ContentLanguage language) {
    if (notes.writeup.byLanguage.isEmpty) return const [];
    final written = [
      for (final block in notes.writeup.pick(language).value)
        (
          title:
              block.heading ??
              notes.chapters[block.chapter].title.pick(language).value,
          blocks: [
            for (final p in block.paragraphs)
              if (_has(p.start))
                _block(
                  StudyGuideBlockKind.explanation,
                  p.text,
                  p.start,
                  end: p.end,
                ),
          ],
        ),
    ].where((s) => s.blocks.isNotEmpty).toList();
    if (written.isEmpty) return const [];

    // Each question and takeaway goes in the section it is said in.
    void place(StudyGuideBlock block) {
      final at = _startOf(block);
      final section = written.lastWhere(
        (s) => _startOf(s.blocks.first) <= at,
        orElse: () => written.first,
      );
      final next = section.blocks.indexWhere((b) => _startOf(b) > at);
      section.blocks.insert(next < 0 ? section.blocks.length : next, block);
    }

    for (final q in notes.questions) {
      if (!_has(q.start)) continue;
      place(
        _block(
          StudyGuideBlockKind.question,
          q.answer.pick(language).value,
          q.start,
          question: q.question.pick(language).value,
        ),
      );
    }
    for (final t in notes.takeaways) {
      if (!_has(t.start)) continue;
      place(
        _block(
          StudyGuideBlockKind.avodah,
          t.text.pick(language).value,
          t.start,
          end: t.end,
        ),
      );
    }

    final starts = [
      for (final s in written)
        for (final b in s.blocks) _startOf(b),
    ];
    // The class's opening goes with the first lines it reads.
    double from(StudyGuideBlock b) =>
        identical(b, written.first.blocks.first) ? 0 : _startOf(b);
    double? to(StudyGuideBlock b) => starts
        .where((s) => s > _startOf(b))
        .fold(null, (first, s) => first == null || s < first ? s : first);
    return [
      for (final s in written)
        StudyGuideSection(
          title: s.title,
          summary: '',
          passages: _passages([
            for (final b in s.blocks)
              (block: b, lines: _linesRead(from: from(b), to: to(b))),
          ]),
        ),
    ];
  }

  /// The lines read from [from] seconds to [to], in the order first read.
  List<String> _linesRead({required double from, required double? to}) => {
    for (final r in readings)
      if (_seconds(r.start) >= from && (to == null || _seconds(r.start) < to))
        r.lineId,
  }.toList();

  /// [blocks] by the lines read during them. A block that reads nothing new
  /// goes on explaining what was read before it.
  static List<StudyGuidePassage> _passages(
    List<({StudyGuideBlock block, List<String> lines})> blocks,
  ) {
    final passages = <({List<String> lines, List<StudyGuideBlock> blocks})>[];
    for (final (:block, :lines) in blocks) {
      if (passages.isEmpty ||
          lines.any((l) => !passages.last.lines.contains(l))) {
        passages.add((lines: lines, blocks: [block]));
      } else {
        passages.last.blocks.add(block);
      }
    }
    return [
      for (final p in passages)
        StudyGuidePassage(lines: p.lines, blocks: p.blocks),
    ];
  }

  StudyGuideBlock _block(
    StudyGuideBlockKind kind,
    String text,
    Duration start, {
    Duration? end,
    String? question,
  }) => StudyGuideBlock(
    kind: kind,
    text: text,
    question: question,
    audio: [
      StudyGuideAudio(
        lecture: classId,
        start: _seconds(start),
        end: end == null ? null : _seconds(end),
      ),
    ],
  );

  static double _startOf(StudyGuideBlock block) => block.audio.single.start!;
}

double _seconds(Duration d) =>
    d.inMicroseconds / Duration.microsecondsPerSecond;

/// The study guide beside the Tanya, in the language the listener reads the
/// notes of the same classes in.
StudyGuidePlugin tanyaStudyGuide(
  TanyaStudyGuides guides, {
  required ClassNotesPlugin notes,
  required TanyaAlignments alignments,
}) => StudyGuidePlugin.watching(
  (ref) {
    final picked = {
      for (final area in guides._catalog.areas)
        area.id: ref.watch(notes.pickedLanguage(area.id)),
    };
    return guides.source(
      languageOf: (own) => picked[own] ?? own,
      words: ref.watch(interfaceWordsProvider),
    );
  },
  hasTranslation: false,
  // The chapters no class reads line by line: the listener's language when
  // its classes learn the chapter, else one that does.
  defaultSeries: (ref, key) => ref
      .watch(alignments.seriesInOrder)
      .where((id) => guides.has(id, key))
      .firstOrNull,
);

/// "Study guide language" in the reading options, while the guide is on: the
/// same choice as on a class's notes.
class TanyaGuideLanguage extends ReaderPlugin {
  const TanyaGuideLanguage(
    this.catalog, {
    required this.notes,
    required this.alignments,
  });

  final EmunasCatalog catalog;
  final ClassNotesPlugin notes;
  final TanyaAlignments alignments;

  @override
  String get id => 'tanyaGuideLanguage';

  @override
  List<ReadingOption> get readingOptions => [_LanguageOption(this)];
}

class _LanguageOption extends ReadingOption {
  const _LanguageOption(this.plugin);

  final TanyaGuideLanguage plugin;

  @override
  Widget? build(BuildContext context, WidgetRef ref, ReaderScope scope) {
    if (!ref.watch(studyGuideViewPref.provider)) return null;
    final guide = ref.watch(studyGuideRefProvider(scope.chapterKey));
    final own = plugin.alignments.areaOfSeries(guide?.series.catalogSeriesId);
    if (own == null) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          context.l10n.pick(en: 'Study guide language', he: 'שפת מדריך הלימוד'),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        SegmentedButton<String>(
          segments: [
            for (final l in plugin.catalog.languages)
              ButtonSegment(value: l.code, label: Text(l.name)),
          ],
          selected: {ref.watch(plugin.notes.pickedLanguage(own)) ?? own},
          showSelectedIcon: false,
          onSelectionChanged: (s) =>
              plugin.notes.pickLanguage(ref, own, s.single),
        ),
      ],
    );
  }
}
