import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart' show PlaybackPositionItem;
import 'package:flutter/foundation.dart' show immutable;
import 'package:l10n/l10n.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import 'reader_model.dart';

/// A shiur on a chapter: one teacher's one time through the text (a series,
/// in the data), with its recordings here as its parts.
@immutable
final class Shiur {
  const Shiur({
    required this.series,
    required this.parts,
    required this.seconds,
    required this.whole,
  });

  final ChapterSeries series;

  /// In the order they are played.
  final List<ChapterAlignmentsLecture> parts;

  /// How long its parts are together.
  final double seconds;

  /// Whether it reads nearly every line that any shiur reads here, or, with
  /// a part whose lines aren't known, may.
  final bool whole;
}

/// Under this share of the lines that are read at all, a shiur is said not
/// to be on the whole text.
const _wholeShare = 0.8;

/// The shiurim on [data]'s chapter, in the data's order.
List<Shiur> shiurimOn(ChapterAlignments data) {
  final read = <String, int>{};
  final followed = {
    for (final line in data.lines)
      for (final r in line.refs) data.lectures[r.lecture].id,
  };
  var lines = 0;
  for (final line in data.lines) {
    if (line.refs.isEmpty) continue;
    lines++;
    for (final id in {
      for (final r in line.refs) data.lectures[r.lecture].seriesId,
    }) {
      read[id] = (read[id] ?? 0) + 1;
    }
  }
  return [
    for (final s in data.series)
      if (partsOf(data, s.id) case final parts)
        Shiur(
          series: s,
          parts: parts,
          seconds: parts.fold(0, (n, p) => n + (p.durationSeconds ?? 0)),
          whole:
              parts.any((p) => !followed.contains(p.id)) ||
              (read[s.id] ?? 0) >= lines * _wholeShare,
        ),
  ];
}

/// The recordings of shiur [seriesId] on [data]'s chapter.
List<ChapterAlignmentsLecture> partsOf(
  ChapterAlignments data,
  String? seriesId,
) => [
  for (final l in data.lectures)
    if (l.seriesId == seriesId) l,
];

/// What [part] is called in short among [parts], its shiur's: by its number
/// where the data numbers them and no two are alike, else by its place among
/// them.
String partName(
  AppLocalizations words,
  ChapterAlignmentsLecture part,
  List<ChapterAlignmentsLecture> parts,
) =>
    int.tryParse(part.part) != null &&
        parts.where((p) => p.part == part.part).length == 1
    ? words.partNumber(part.part)
    : isolated(
        '${parts.indexWhere((p) => p.id == part.id) + 1}/${parts.length}',
      );

/// Where a shiur is started on a chapter, or gone on with.
@immutable
final class ShiurStart {
  const ShiurStart(this.part, this.at, {required this.resumes});

  final ChapterAlignmentsLecture part;
  final Duration at;

  /// Whether some of it was heard already.
  final bool resumes;

  @override
  bool operator ==(Object other) =>
      other is ShiurStart &&
      other.part.id == part.id &&
      other.at == at &&
      other.resumes == resumes;

  @override
  int get hashCode => Object.hash(part.id, at, resumes);
}

/// Where the shiur of [parts] goes on on [data]'s chapter, by the places
/// [saved] in its parts: in the part heard last, or in the one after it once
/// that was finished. With nothing heard here, or all of it, it is its first
/// part's start on the chapter. Null when it has no part here. A part that
/// goes [on] into another chapter is done here once it has read its last line,
/// or, when it reads none, once it comes to the next one ([leaves], null for a
/// class that ends here).
/// One that is on the chapter [beside] this is no beginning, while there is
/// another.
ShiurStart? shiurStart(
  ChapterAlignments data,
  List<ChapterAlignmentsLecture> parts,
  Map<String, PlaybackPositionItem> saved, {
  bool Function(String lectureId)? on,
  Duration? Function(String lectureId)? leaves,
  bool Function(String lectureId)? beside,
}) {
  if (parts.isEmpty) return null;
  Duration startOf(ChapterAlignmentsLecture p) =>
      durationOfSeconds(p.chapterStartSeconds ?? 0);
  int? last;
  for (final (i, p) in parts.indexed) {
    final at = saved[p.id];
    if (at == null || at.position <= startOf(p)) continue;
    if (last == null ||
        at.updatedAt.isAfter(saved[parts[last].id]!.updatedAt)) {
      last = i;
    }
  }
  if (last != null) {
    final part = parts[last];
    final at = resumePoint(saved[part.id]);
    if (at != null &&
        (!(on?.call(part.id) ?? false) ||
            _isHere(data, part, at, leaves?.call(part.id)))) {
      return ShiurStart(part, at, resumes: true);
    }
    if (last + 1 < parts.length) {
      final next = parts[last + 1];
      return ShiurStart(next, startOf(next), resumes: true);
    }
  }
  final first = parts.firstWhere(
    (p) => !(beside?.call(p.id) ?? false),
    orElse: () => parts.first,
  );
  return ShiurStart(first, startOf(first), resumes: false);
}

/// Whether [part], one of several chapters, is still on [data]'s [at] a place
/// past its start there. [leaves]: where it goes on into the next.
bool _isHere(
  ChapterAlignments data,
  ChapterAlignmentsLecture part,
  Duration at,
  Duration? leaves,
) {
  final end = _endOf(data, part);
  if (end != null) return at <= end;
  return leaves == null || at < leaves;
}

/// Where [part] has read its last line on [data]'s chapter; null when it
/// reads none.
Duration? _endOf(ChapterAlignments data, ChapterAlignmentsLecture part) {
  final index = data.lectureIndex(part.id)!;
  double? end;
  for (final line in data.lines) {
    for (final r in line.refs) {
      if (r.lecture == index && r.endSeconds > (end ?? 0)) end = r.endSeconds;
    }
  }
  return end == null ? null : durationOfSeconds(end);
}
