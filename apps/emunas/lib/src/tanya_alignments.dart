import 'package:app_shell/app_shell.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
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
/// the choice of language ([tanyaSeriesWording]).
class TanyaAlignments {
  TanyaAlignments(EmunasCatalog catalog, TanyaTimings timings) {
    final labels = ClassLabels(catalog);
    for (final (:area, series: group) in tanyaSeries(catalog)) {
      // As the home page names the area; the interface is in English.
      final title = area.title.pick(catalog.language('en')).value;
      final chapters = _areas[area.id] ??= {};
      _areaOfSeries[group.id] = area.id;
      for (final c in group.classes) {
        _areaOf[c.id] = area.id;
        final readings = timings.classes[c.id] ?? const <TanyaReading>[];
        final started = <String>{};
        for (final r in readings) {
          final key = TanyaChapters.keys[r.chapter];
          final chapter = chapters[key] ??= _Chapter();
          if (started.add(key)) {
            chapter.lectures.add(
              ChapterAlignmentsLecture(
                id: c.id,
                url: c.audioUrl,
                title: labels.title(c),
                seriesId: group.id,
                series: title,
                part: '',
                durationSeconds: _seconds(c.duration),
                alignment: '',
                // Only what comes before the class's first chapter is an
                // introduction to offer; a later one starts at its line.
                chapterStartSeconds: started.length == 1
                    ? 0
                    : _seconds(r.start),
              ),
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
  }

  final _areas = <String, Map<String, _Chapter>>{};
  final _areaOfSeries = <String, String>{};
  final _areaOf = <String, String>{};

  /// The classes that read [chapterKey]; null when none does. Those of the
  /// area [first] lead, which makes them the ones the reader starts with; the
  /// others follow in the catalog's order.
  ChapterAlignments? of(String chapterKey, {required String? first}) {
    final lectures = <ChapterAlignmentsLecture>[];
    final lines = <String, List<ChapterAlignmentsRef>>{};
    for (final area in [
      if (_areas.containsKey(first)) first,
      ..._areas.keys.where((a) => a != first),
    ]) {
      final chapter = _areas[area]![chapterKey];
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
  /// in the reader: the one of the Tanya class in the player, else the one
  /// chosen on the home page. Null for neither: the catalog's first.
  late final area = Provider<String?>(
    (ref) =>
        _areaOf[ref.watch(
          playbackProvider.select((s) => s.currentLecture?.id),
        )] ??
        ref.watch(currentAreaProvider)?.id,
  );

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
  late final Override override = chapterAlignmentsProvider.overrideWith(
    (ref, key) async => of(key, first: ref.watch(area)),
  );
}

/// The reader's words for a choice between languages.
const tanyaSeriesWording = SeriesWording(
  name: 'Language of the classes',
  another: 'a class in another language',
  noneOnLine: 'No class in this language reads this line',
  noneOnChapter: 'No class in your language reads this perek',
);

class _Chapter {
  final lectures = <ChapterAlignmentsLecture>[];
  final lines = <String, List<ChapterAlignmentsRef>>{};
}

double _seconds(Duration d) =>
    d.inMicroseconds / Duration.microsecondsPerSecond;
