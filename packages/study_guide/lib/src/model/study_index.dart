import 'dart:convert';

import 'json_read.dart';

/// A published list of study guides: every series with a guide, and for
/// each chapter it covers, its file and the classes it was written from.
/// The app finds a playing class's guide through this alone.
///
/// It reads both editions' indexes ([StudyEdition]): the public one
/// (`/data/v1/study/index.json`, `chapters` a list of `{chapter, path}`)
/// and the beta export (`/data/study-beta/index.json`, `chapters` a map by
/// chapter key of `{file}`). A file is relative to the edition's folder
/// either way.
final class StudyIndex {
  const StudyIndex({this.generated, required this.series});

  /// [body] parsed leniently: entries missing what they need are left out,
  /// unknown keys ignored. A [FormatException] when it is not JSON, not an
  /// object, or of another schema version.
  factory StudyIndex.parse(String body) =>
      StudyIndex.fromJson(jsonDecode(body));

  factory StudyIndex.fromJson(Object? json) {
    final map = topLevel(json, 'study index');
    return StudyIndex(
      generated: asString(map['generated']),
      series: [
        for (final s in asList(map['series']))
          if (StudySeries.fromJson(s) case final series?) series,
      ],
    );
  }

  /// When the export was made, as it says (not interpreted).
  final String? generated;
  final List<StudySeries> series;

  /// The guides of chapter [chapterKey], one per series that has one, in
  /// the index's order.
  List<StudyGuideRef> guidesOf(String chapterKey) => [
    for (final s in series)
      if (s.chapters[chapterKey] case final entry?)
        StudyGuideRef(s, chapterKey, entry),
  ];
}

/// One study series (a teacher's class series written up as guides).
final class StudySeries {
  const StudySeries({
    required this.id,
    required this.catalogSeriesId,
    this.teacher,
    this.title,
    required this.chapters,
  });

  /// Null without an id or a catalog series id.
  static StudySeries? fromJson(Object? json) {
    final map = asMap(json);
    final id = asText(map?['id']);
    final catalog = asText(map?['catalogSeriesId']);
    if (map == null || id == null || catalog == null) return null;
    final chapters = <String, StudyChapterEntry>{};
    void add(String? key, Object? value) {
      if (key == null || chapters.containsKey(key)) return;
      if (StudyChapterEntry.fromJson(value) case final entry?) {
        chapters[key] = entry;
      }
    }

    switch (map['chapters']) {
      // The beta export's: by chapter key.
      case final Map<Object?, Object?> byKey:
        for (final MapEntry(:key, :value) in byKey.entries) {
          add(asText(key), value);
        }
      // The public edition's: in chapter order, each naming its chapter.
      case final List<Object?> list:
        for (final value in list) {
          add(asText(asMap(value)?['chapter']), value);
        }
    }
    return StudySeries(
      id: id,
      catalogSeriesId: catalog,
      teacher: asText(map['teacher']),
      title: asText(map['title']),
      chapters: chapters,
    );
  }

  /// The study series' own id (its directory in the sections repo).
  final String id;

  /// The catalog series its classes are in: the reader's teacher id.
  final String catalogSeriesId;
  final String? teacher;
  final String? title;

  /// By chapter key (`chapter_09`).
  final Map<String, StudyChapterEntry> chapters;
}

/// A series' guide of one chapter, as the index lists it.
final class StudyChapterEntry {
  const StudyChapterEntry({
    required this.file,
    this.status,
    this.stale = false,
    required this.lectures,
  });

  /// Null without a file (`file` in the beta export, `path` in the public
  /// edition).
  static StudyChapterEntry? fromJson(Object? json) {
    final map = asMap(json);
    final file = asText(map?['file']) ?? asText(map?['path']);
    if (map == null || file == null) return null;
    return StudyChapterEntry(
      file: file,
      status: asText(map['status']),
      stale: map['stale'] == true,
      lectures: [
        for (final l in asList(map['lectures']))
          if (StudyLectureSpan.fromJson(l) case final span?) span,
      ],
    );
  }

  /// The guide's file, relative to its edition's folder.
  final String file;

  /// `draft`, `edited` or `reviewed`, as written.
  final String? status;

  /// The chapter's text changed since the guide was written.
  final bool stale;

  /// The classes it was written from, in class order.
  final List<StudyLectureSpan> lectures;

  /// [lectureId]'s place in [lectures], or null when it isn't one.
  int? lectureIndex(String lectureId) {
    final i = lectures.indexWhere((l) => l.id == lectureId);
    return i < 0 ? null : i;
  }
}

/// A class's part on a chapter: from [start] to [end] seconds into it, and
/// the chapter it reads on into, if any.
final class StudyLectureSpan {
  const StudyLectureSpan({
    required this.id,
    this.start,
    this.end,
    this.continuesIn,
  });

  /// Null without an id.
  static StudyLectureSpan? fromJson(Object? json) {
    final map = asMap(json);
    final id = asText(map?['id']);
    if (map == null || id == null) return null;
    return StudyLectureSpan(
      id: id,
      start: asNum(map['start']),
      end: asNum(map['end']),
      continuesIn: asText(map['continuesIn']),
    );
  }

  /// Catalog lecture id.
  final String id;
  final double? start;
  final double? end;

  /// The next chapter's key, when the class reads on into it.
  final String? continuesIn;
}

/// A series' guide of a chapter: what the index says about it.
final class StudyGuideRef {
  const StudyGuideRef(this.series, this.chapterKey, this.entry);

  final StudySeries series;
  final String chapterKey;
  final StudyChapterEntry entry;

  @override
  bool operator ==(Object other) =>
      other is StudyGuideRef &&
      other.series.id == series.id &&
      other.chapterKey == chapterKey &&
      other.entry.file == entry.file;

  @override
  int get hashCode => Object.hash(series.id, chapterKey, entry.file);

  @override
  String toString() => 'StudyGuideRef(${series.id}, $chapterKey)';
}
