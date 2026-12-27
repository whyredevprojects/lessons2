import 'dart:math' as math;

import 'package:app_shell/app_shell.dart'
    show interfaceLanguageProvider, interfaceWordsProvider;
import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:chassidus_archive_snapshot/chassidus_archive_snapshot.dart';
import 'package:class_notes/class_notes.dart' show ClassNotesPlugin;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_guide/study_guide.dart';
import 'package:text_shell/text_shell_plugin.dart';

import 'archive_notes.dart';
import 'sefarim_text.dart';
import 'snapshot_files.dart';

/// The study guides beside the sefarim, put together from the notes on the
/// classes that learn a chapter: each part of a class, in the order it is
/// said, beside the lines being read at the time, with the stories told.
///
/// Which class reads which line when, and what its notes say, are the
/// data's. The notes' questions have no answers and some parts have only a
/// title: neither is shown here, but on the class's page.
class ArchiveStudyGuides {
  ArchiveStudyGuides(this.sefarim, this._load);

  final SefarimText sefarim;
  final LoadAsset _load;

  /// How many readings in a row make a chapter one the class learns; fewer is
  /// a line quoted on the way.
  static const _learns = 3;

  /// The most classes of a series put in one guide. More on one chapter are
  /// years of teaching it over and over, not one way through it: each is then
  /// a guide of its own.
  static const mostClasses = 8;

  /// The notes of the classes on the sefarim, by the files read last: enough
  /// for a chapter and its neighbours (28 is the most one needs).
  final _packs = <int, Future<Map<String, RecordingNotes>>>{};
  static const _kept = 32;

  Future<RecordingNotes?> _notesOf(Recording r) async {
    final pack = r.notesPack;
    if (pack == null) return null;
    final notes = _packs.remove(pack) ?? _read(pack);
    _packs[pack] = notes;
    if (_packs.length > _kept) _packs.remove(_packs.keys.first);
    return (await notes)[r.id];
  }

  Future<Map<String, RecordingNotes>> _read(int pack) async => {
    for (final MapEntry(:key, :value) in parseNotes(
      await _load(notesAsset(pack)),
    ).entries)
      if (sefarim.chaptersOfClass.containsKey(key)) key: value,
  };

  /// What [r] says while learning [key], as far as its notes tell: null when
  /// it only quotes the chapter, or has no notes of what it says there.
  Future<_ClassPart?> _partOf(Recording r, String key) async {
    if (r.notesPack == null) return null;
    final readings = await sefarim.readingsOf(r);
    if (readings.where((v) => v.chapter == key).length < _learns) return null;

    // The chapters it learns, each from when.
    final starts = <({String key, Duration at})>[];
    for (var i = 0; i < readings.length;) {
      final chapter = readings[i].chapter;
      var next = i + 1;
      while (next < readings.length && readings[next].chapter == chapter) {
        next++;
      }
      if (next - i >= _learns && starts.lastOrNull?.key != chapter) {
        starts.add((
          key: chapter,
          // What comes before the first reading leads up to it.
          at: starts.isEmpty ? Duration.zero : readings[i].at.start,
        ));
      }
      i = next;
    }
    if (starts.every((s) => s.key != key)) return null;

    final notes = await _notesOf(r);
    if (notes == null) return null;
    final sections = <_Section>[];
    Duration? from, to;
    String? continuesIn;
    for (final (i, start) in starts.indexed) {
      if (start.key != key) continue;
      final next = i + 1 < starts.length ? starts[i + 1] : null;
      from ??= start.at;
      to = next?.at;
      continuesIn = next?.key;
      bool here(Duration at) => at >= start.at && (to == null || at < to);
      final said = [
        for (final m in notes.outline)
          if (m.text != null && here(m.start)) m,
      ];
      for (final (j, part) in said.indexed) {
        final end = j + 1 < said.length ? said[j + 1].start : to;
        bool during(Duration at) =>
            // The class's opening goes with the first lines it reads.
            (j == 0 ? here(at) : at >= part.start) && (end == null || at < end);
        sections.add((
          part: part,
          end: end,
          lines: {
            for (final v in readings)
              if (v.chapter == key && during(v.at.start)) v.line,
          },
          stories: [
            for (final s in notes.stories)
              if (s.text != null && during(s.start)) s,
          ],
        ));
      }
    }
    if (sections.isEmpty) return null;
    final last = [
      sections.last.part.start,
      readings.last.at.end,
      ?r.duration,
    ].reduce((a, b) => a > b ? a : b);
    return _ClassPart(
      recording: r,
      notes: notes,
      start: from!,
      end: to ?? last,
      continuesIn: continuesIn,
      sections: sections,
    );
  }

  /// The guides of [key] from the classes [shows] lets through: one for each
  /// series of a speaker, its classes in the series' order. The first are
  /// those that get through the chapter (as much of it as any does) in the
  /// fewest classes.
  Future<List<_Guide>> _guidesOf(
    String key,
    bool Function(Recording) shows,
  ) async {
    final parts = await Future.wait([
      for (final r in sefarim.classesOn(key, shows)) _partOf(r, key),
    ]);
    final courses = <String, List<_ClassPart>>{};
    for (final part in parts.nonNulls) {
      (courses[_courseOf(part.recording)] ??= []).add(part);
    }
    final guides = [
      for (final MapEntry(key: course, value: classes) in courses.entries)
        if (classes.length > mostClasses)
          for (final c in classes) _Guide('$course.${c.recording.id}', [c])
        else
          _Guide(course, _inOrder(classes)),
    ];
    final most = guides.fold(0, (n, g) => math.max(n, g.linesRead));
    // One that leaves out more than a tenth of what the fullest one reads
    // comes after those that don't.
    int rank(_Guide g) =>
        g.linesRead * 10 >= most * 9 ? g.classes.length : mostClasses + 1;
    return guides..sort((a, b) {
      final byClasses = rank(a).compareTo(rank(b));
      if (byClasses != 0) return byClasses;
      final byLines = b.linesRead.compareTo(a.linesRead);
      return byLines != 0 ? byLines : a.id.compareTo(b.id);
    });
  }

  /// A class in no series is a course of its own.
  static String _courseOf(Recording r) =>
      '${SefarimText.seriesIdOf(r)}.${r.group?.id ?? r.id}';

  static List<_ClassPart> _inOrder(List<_ClassPart> classes) {
    final order = classes.first.recording.group?.recordings;
    if (order == null) return classes;
    return classes..sort(
      (a, b) =>
          order.indexOf(a.recording).compareTo(order.indexOf(b.recording)),
    );
  }

  /// The guides made of the classes [shows] lets through, in [language], with
  /// the names of speakers and chapters in the interface's ([words]).
  LibraryStudySource source({
    bool Function(Recording) shows = _all,
    String language = ArchiveNotes.defaultLanguage,
    AppLocalizations? words,
  }) => _ArchiveStudySource(this, shows, language, words ?? englishWords);

  static bool _all(Recording _) => true;
}

class _ArchiveStudySource extends LibraryStudySource {
  _ArchiveStudySource(this._guides, this._shows, this._language, this._words);

  final ArchiveStudyGuides _guides;
  final bool Function(Recording) _shows;
  final String _language;
  final AppLocalizations _words;

  /// A guide is named by its chapter and classes, so that it is another one
  /// when other classes are in it.
  static const _separator = '|';

  @override
  Future<StudyIndex?> indexOf(String chapterKey) async => StudyIndex(
    series: [
      for (final g in await _guides._guidesOf(chapterKey, _shows))
        StudyIndexSeries(
          id: g.id,
          catalogSeriesId: SefarimText.seriesIdOf(g.classes.first.recording),
          teacher: SefarimText.teacherOf(g.classes.first.recording, _words),
          title: '',
          chapters: [
            StudyIndexChapter(
              chapter: chapterKey,
              path: [
                chapterKey,
                for (final c in g.classes) c.recording.id,
              ].join(_separator),
              status: StudyIndexChapterStatus.draft,
              lectures: [
                for (final c in g.classes)
                  StudyIndexLecture(
                    id: c.recording.id,
                    start: _seconds(c.start),
                    end: _seconds(c.end),
                    continuesIn: c.continuesIn,
                  ),
              ],
            ),
          ],
        ),
    ],
  );

  Future<(String, List<_ClassPart>)> _read(String file) async {
    final [key, ...ids] = file.split(_separator);
    final index = _guides.sefarim.index;
    final parts = await Future.wait([
      for (final id in ids)
        if (index.byId[id] case final row?)
          _guides._partOf(index.catalog.recordings[row], key),
    ]);
    return (key, parts.nonNulls.toList());
  }

  @override
  Future<StudyGuide?> chapter(String file) async {
    final (key, classes) = await _read(file);
    if (classes.isEmpty) return null;
    return StudyGuide(
      series: SefarimText.seriesIdOf(classes.first.recording),
      chapter: key,
      title: _guides.sefarim.nameOf(key, _words),
      status: StudyGuideStatus.draft,
      provenance: const StudyGuideProvenance(
        method: StudyGuideProvenanceMethod.generated,
      ),
      overview: [
        for (final c in classes)
          if (c.notes.summary case final summary?) _in(summary),
      ].join('\n\n'),
      sections: [for (final c in classes) ...c.sections.map((s) => _of(c, s))],
    );
  }

  @override
  Future<Map<String, String>> notices(String file) async => {
    for (final c in (await _read(file)).$2) c.recording.id: _in(c.notes.notice),
  };

  String _in(Bilingual text) =>
      (_language == 'he' ? text.he : text.en) ?? text.text;

  StudyGuideSection _of(_ClassPart c, _Section s) => StudyGuideSection(
    title: _in(s.part.title),
    summary: '',
    passages: [
      StudyGuidePassage(
        lines: s.lines.toList(),
        blocks: [
          _block(
            c,
            StudyGuideBlockKind.explanation,
            s.part,
            end: s.end ?? c.end,
          ),
          for (final story in s.stories)
            _block(c, StudyGuideBlockKind.story, story),
        ],
      ),
    ],
  );

  StudyGuideBlock _block(
    _ClassPart c,
    StudyGuideBlockKind kind,
    NoteMoment said, {
    Duration? end,
  }) => StudyGuideBlock(
    kind: kind,
    // An explanation's is its section's.
    title: kind == StudyGuideBlockKind.explanation ? null : _in(said.title),
    text: _in(said.text!),
    audio: [
      StudyGuideAudio(
        lecture: c.recording.id,
        start: _seconds(said.start),
        end: end == null ? null : _seconds(end),
      ),
    ],
  );
}

/// One guide of a chapter: a series' [classes] on it.
final class _Guide {
  _Guide(this.id, this.classes)
    : linesRead = {
        for (final c in classes)
          for (final s in c.sections) ...s.lines,
      }.length;

  final String id;
  final List<_ClassPart> classes;
  final int linesRead;
}

/// A part of a class: what the notes say of it, until when, the lines read
/// meanwhile and the stories told.
typedef _Section = ({
  NoteMoment part,
  Duration? end,
  Set<String> lines,
  List<NoteMoment> stories,
});

/// What one class says on one chapter.
final class _ClassPart {
  const _ClassPart({
    required this.recording,
    required this.notes,
    required this.start,
    required this.end,
    required this.continuesIn,
    required this.sections,
  });

  final Recording recording;
  final RecordingNotes notes;
  final Duration start;
  final Duration end;
  final String? continuesIn;
  final List<_Section> sections;
}

double _seconds(Duration d) =>
    d.inMicroseconds / Duration.microsecondsPerSecond;

/// The study guide beside the sefarim, from the classes the reader shows, in
/// the language the listener reads the notes in, of whichever teacher has one:
/// the text gives no sign of who does. Off until the reader turns it on.
List<ReaderPlugin> archiveStudyGuide(
  ArchiveStudyGuides guides, {
  required ClassNotesPlugin notes,
}) => [
  StudyGuidePlugin.watching(
    (ref) => guides.source(
      shows: guides.sefarim.watchShown(ref, (_) => true),
      language:
          ref.watch(notes.pickedLanguage(ArchiveNotes.defaultLanguage)) ??
          ref.watch(interfaceLanguageProvider).code,
      words: ref.watch(interfaceWordsProvider),
    ),
    hasTranslation: false,
    anyTeacher: true,
  ),
  ArchiveGuideLanguage(notes),
];

/// "Study guide language" in the reading options, where a guide shows: the
/// same choice as on a class's notes.
class ArchiveGuideLanguage extends ReaderPlugin {
  const ArchiveGuideLanguage(this.notes);

  final ClassNotesPlugin notes;

  @override
  String get id => 'archiveGuideLanguage';

  @override
  List<ReadingOption> get readingOptions => [_LanguageOption(notes)];
}

class _LanguageOption extends ReadingOption {
  const _LanguageOption(this.notes);

  final ClassNotesPlugin notes;

  @override
  Widget? build(BuildContext context, WidgetRef ref, ReaderScope scope) {
    if (!ref.watch(studyGuideShownProvider(scope.chapterKey))) return null;
    const own = ArchiveNotes.defaultLanguage;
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
            for (final l in ArchiveNotes.languages.values)
              ButtonSegment(value: l.code, label: Text(l.name)),
          ],
          selected: {
            ref.watch(notes.pickedLanguage(own)) ??
                ref.watch(interfaceLanguageProvider).code,
          },
          showSelectedIcon: false,
          onSelectionChanged: (s) => notes.pickLanguage(ref, own, s.single),
        ),
      ],
    );
  }
}
