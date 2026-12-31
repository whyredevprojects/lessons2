import 'package:app_shell/app_shell.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:l10n/l10n.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart'
    show
        ChapterAlignments,
        ChapterAlignmentsLecture,
        ChapterAlignmentsLine,
        ChapterAlignmentsRef;
import 'package:text_shell/text_shell.dart'
    show SeriesWording, chapterAlignmentsProvider, textSettingsProvider;

import 'class_labels.dart';
import 'tanya_chapters.dart';

/// Which Tanya classes read which lines, in every language: each language's
/// classes are a series of their own to the reader, so its series picker is
/// the choice of language ([tanyaSeriesWording]). A class without timings is
/// on the chapter it opens ([tanyaChapters]), or on each of those the timings
/// say it starts, and reads none of their lines: it is counted, picked and
/// played like the others, without following along.
class TanyaAlignments {
  TanyaAlignments(this._catalog, this._timings) {
    for (final (:area, :series) in tanyaSeries(_catalog)) {
      _areaOfSeries[series.id] = area.id;
      for (final c in series.classes) {
        _areaOf[c.id] = area.id;
      }
    }
  }

  final EmunasCatalog _catalog;
  final TanyaTimings _timings;

  /// The chapters of each area, with the titles in [words].
  Map<String, Map<String, _Chapter>> _areasIn(AppLocalizations words) =>
      _areas[words.localeName] ??= _read(words);

  Map<String, Map<String, _Chapter>> _read(AppLocalizations words) {
    final areas = <String, Map<String, _Chapter>>{};
    final labels = ClassLabels(_catalog, words);
    final opens = tanyaChapters(_catalog);
    for (final (:area, series: group) in tanyaSeries(_catalog)) {
      final title = words.languageName(area.id);
      final chapters = areas[area.id] ??= {};
      for (final c in group.classes) {
        ChapterAlignmentsLecture lecture({required double from}) =>
            ChapterAlignmentsLecture(
              id: c.id,
              url: c.audioUrl,
              title: labels.title(c),
              seriesId: group.id,
              series: title,
              part: '',
              durationSeconds: _seconds(c.duration),
              alignment: '',
              chapterStartSeconds: from,
            );
        final readings = _timings.classes[c.id] ?? const <TanyaReading>[];
        if (readings.isEmpty) {
          if (_timings.starts[c.id] case final starts?) {
            for (final s in starts) {
              (chapters[TanyaChapters.keys[s.chapter]] ??= _Chapter()).lectures
                  .add(lecture(from: _seconds(s.start)));
            }
          } else if (opens[c.id] case final key?) {
            (chapters[key] ??= _Chapter()).lectures.add(lecture(from: 0));
          }
          continue;
        }
        final started = <String>{};
        for (final r in readings) {
          final key = TanyaChapters.keys[r.chapter];
          final chapter = chapters[key] ??= _Chapter();
          if (started.add(key)) {
            chapter.lectures.add(
              // Only what comes before the class's first chapter is an
              // introduction to offer; a later one starts at its line.
              lecture(from: started.length == 1 ? 0 : _seconds(r.start)),
            );
          }
          (chapter.lines[r.lineId] ??= []).add(
            ChapterAlignmentsRef(
              lecture: chapter.lectures.length - 1,
              startSeconds: _seconds(r.start),
              endSeconds: _seconds(r.end),
              confidence: r.confidence,
            ),
          );
        }
      }
    }
    return areas;
  }

  final _areas = <String, Map<String, Map<String, _Chapter>>>{};
  final _areaOfSeries = <String, String>{};
  final _areaOf = <String, String>{};

  /// The classes on [chapterKey]; null when there is none. Those of the
  /// area [first] lead, which makes them the ones the reader starts with; the
  /// others follow in the catalog's order.
  ChapterAlignments? of(
    String chapterKey, {
    required String? first,
    required AppLocalizations words,
  }) {
    final areas = _areasIn(words);
    final lectures = <ChapterAlignmentsLecture>[];
    final lines = <String, List<ChapterAlignmentsRef>>{};
    for (final area in [
      if (areas.containsKey(first)) first,
      ...areas.keys.where((a) => a != first),
    ]) {
      final chapter = areas[area]![chapterKey];
      if (chapter == null) continue;
      final before = lectures.length;
      lectures.addAll(chapter.lectures);
      for (final MapEntry(key: line, value: refs) in chapter.lines.entries) {
        (lines[line] ??= []).addAll([
          for (final r in refs)
            ChapterAlignmentsRef(
              lecture: before + r.lecture,
              startSeconds: r.startSeconds,
              endSeconds: r.endSeconds,
              confidence: r.confidence,
            ),
        ]);
      }
    }
    if (lectures.isEmpty) return null;
    return ChapterAlignments(
      chapter: chapterKey,
      lectures: List.unmodifiable(lectures),
      lines: [
        for (final MapEntry(:key, :value) in lines.entries)
          ChapterAlignmentsLine(lineId: key, refs: List.unmodifiable(value)),
      ],
    );
  }

  /// The language (area) of the Tanya series [seriesId].
  String? areaOfSeries(String? seriesId) => _areaOfSeries[seriesId];

  /// The area whose classes the text starts with while no language is picked
  /// in the reader: the one of the Tanya class in the player, else the only
  /// one the listener shows classes in. Null for neither: the catalog's first.
  late final area = Provider<String?>(
    (ref) =>
        _areaOf[ref.watch(
          playbackProvider.select((s) => s.currentLecture?.id),
        )] ??
        _onlyShown(ref.watch(hiddenLanguagesProvider)),
  );

  String? _onlyShown(Set<String> hidden) {
    final shown = {..._areaOfSeries.values}.difference(hidden);
    return shown.length == 1 ? shown.single : null;
  }

  /// The Tanya series, the one the listener is likeliest to want first: the
  /// one picked in the reader, else [area]'s.
  late final seriesInOrder = Provider<List<String>>((ref) {
    final picked = ref.watch(
      textSettingsProvider.select((s) => s.preferredSeriesId),
    );
    final area = ref.watch(this.area);
    int rank(String id) => id == picked
        ? 0
        : _areaOfSeries[id] == area
        ? 1
        : 2;
    return [
      for (var r = 0; r < 3; r++)
        ..._areaOfSeries.keys.where((id) => rank(id) == r),
    ];
  });

  /// Gives the text reader these alignments, after `textReaderOverrides`.
  late final List<Override> overrides = [
    chapterAlignmentsProvider.overrideWith(
      (ref, key) async => of(
        key,
        first: ref.watch(area),
        words: ref.watch(interfaceWordsProvider),
      ),
    ),
  ];
}

/// The reader's words for a choice between languages.
SeriesWording tanyaSeriesWording(AppLocalizations words) => words.pick(
  en: const SeriesWording(
    name: 'Language of the classes',
    another: 'a class in another language',
    noneOnLine: 'No class in this language reads this line',
    noneOnChapter: 'No class in your language reads this perek',
  ),
  he: const SeriesWording(
    name: 'שפת השיעורים',
    another: 'שיעור בשפה אחרת',
    noneOnLine: 'אין שיעור בשפה זו על שורה זו',
    noneOnChapter: 'אין שיעור בשפה שנבחרה על פרק זה',
  ),
);

class _Chapter {
  final lectures = <ChapterAlignmentsLecture>[];
  final lines = <String, List<ChapterAlignmentsRef>>{};
}

double _seconds(Duration d) =>
    d.inMicroseconds / Duration.microsecondsPerSecond;
