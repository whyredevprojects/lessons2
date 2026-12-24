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
import 'package:text_shell/text_shell.dart' show chapterAlignmentsProvider;

import 'class_labels.dart';
import 'tanya_chapters.dart';

/// Which Tanya classes read which lines, one area (language) at a time: the
/// reader takes every class it is given for one the listener may want, and
/// someone listening in English shouldn't get a line in Yiddish.
class TanyaAlignments {
  TanyaAlignments(EmunasCatalog catalog, TanyaTimings timings) {
    final labels = ClassLabels(catalog);
    for (final (:area, series: group) in tanyaSeries(catalog)) {
      final title = group.title.pick(catalog.language(area.id)).value;
      final chapters = _areas[area.id] ??= {};
      _seriesOf[area.id] = group.id;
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
  final _seriesOf = <String, String>{};
  final _areaOf = <String, String>{};

  /// The classes of [area] that read [chapterKey]; null when none does. The
  /// lines are in the order they are first read.
  ChapterAlignments? of(String chapterKey, {required String? area}) {
    final chapter = _areas[area]?[chapterKey];
    if (chapter == null) return null;
    return ChapterAlignments(
      chapter: chapterKey,
      lectures: List.unmodifiable(chapter.lectures),
      lines: [
        for (final MapEntry(:key, :value) in chapter.lines.entries)
          ChapterAlignmentsLine(lineId: key, refs: List.unmodifiable(value)),
      ],
    );
  }

  /// The area whose classes the text goes with: the one of the Tanya class
  /// in the player, else the one the listener chose.
  late final area = Provider<String?>(
    (ref) =>
        _areaOf[ref.watch(
          playbackProvider.select((s) => s.currentLecture?.id),
        )] ??
        ref.watch(currentAreaProvider)?.id,
  );

  /// The Tanya series of [area].
  late final series = Provider<String?>((ref) => _seriesOf[ref.watch(area)]);

  /// Gives the text reader these alignments, after `textReaderOverrides`.
  late final Override override = chapterAlignmentsProvider.overrideWith(
    (ref, key) async => of(key, area: ref.watch(area)),
  );
}

class _Chapter {
  final lectures = <ChapterAlignmentsLecture>[];
  final lines = <String, List<ChapterAlignmentsRef>>{};
}

double _seconds(Duration d) =>
    d.inMicroseconds / Duration.microsecondsPerSecond;
