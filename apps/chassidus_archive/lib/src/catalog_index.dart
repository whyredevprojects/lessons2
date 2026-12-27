import 'dart:math' as math;

import 'package:chassidus_archive_data/chassidus_archive_data.dart';

/// The catalog turned around: which classes each subject and speaker has.
/// Classes are their places in the catalog's list, in rising order.
class CatalogIndex {
  CatalogIndex(this.catalog) {
    for (final (i, s) in catalog.subjects.indexed) {
      subject[s.id] = s;
      _at[s] = i;
      (children[s.parent] ??= []).add(s);
    }
    for (final list in children.values) {
      list.sort((a, b) => a.order.compareTo(b.order));
    }
    for (final s in catalog.speakers) {
      speaker[s.id] = s;
    }
    for (final r in catalog.recordings) {
      byId[r.id] = r.index;
      (_bySpeaker[r.speaker?.id] ??= []).add(r.index);
      for (final s in subjectsOf(r)) {
        (_bySubject[s] ??= []).add(r.index);
      }
    }
    for (final r in catalog.recordings) {
      if (r.round case final round?) {
        _rounds[(r.speaker?.id, round.about, round.id)] = round;
      }
    }
    for (final g in catalog.groups) {
      group[g.id] = g;
    }
    // Where each subject comes when its facet is read from its beginning.
    var rank = 0;
    void visit(Subject s) {
      _rank[s] = rank++;
      children[s]?.forEach(visit);
    }

    children[null]?.forEach(visit);
  }

  final ArchiveCatalog catalog;

  /// By id.
  final subject = <String, Subject>{};
  final speaker = <int, Speaker>{};
  final byId = <String, int>{};
  final group = <String, RecordingGroup>{};

  /// What is right under a subject, in order; under null, the top ones.
  final children = <Subject?, List<Subject>>{};

  /// The class [id] names, or named before a later version of the data put it
  /// under another id; null when there is none.
  int? rowOf(String id) => byId[id] ?? byId[catalog.movedRecordings[id]];

  /// As [rowOf], of a series.
  RecordingGroup? groupOf(String id) =>
      group[id] ?? group[catalog.movedGroups[id]];

  final _rounds = <(int?, Subject, String), Round>{};

  /// The time [speaker] taught [about] that [id] names.
  Round? round(int? speaker, Subject about, String id) =>
      _rounds[(speaker, about, id)];

  final _at = <Subject, int>{};
  final _rank = <Subject, int>{};
  final _bySpeaker = <int?, List<int>>{};
  final _bySubject = <Subject, List<int>>{};

  /// Null for the classes whose speaker isn't known.
  List<int> rowsOfSpeaker(int? id) => _bySpeaker[id] ?? const [];

  /// With those of the subjects under [s].
  List<int> rowsOfSubject(Subject s) => _bySubject[s] ?? const [];

  /// Every subject [r] is filed under, those above its own included.
  Set<Subject> subjectsOf(Recording r) => _subjects[r.index] ??= _above(r);

  late final _subjects = List<Set<Subject>?>.filled(
    catalog.recordings.length,
    null,
  );

  Set<Subject> _above(Recording r) {
    final all = <Subject>{};
    for (Subject? s in r.subjects) {
      while (s != null && all.add(s)) {
        s = s.parent;
      }
    }
    return all;
  }

  bool isUnder(Recording r, Subject subject) => subjectsOf(r).contains(subject);

  /// The order classes are listed in: by their place in the text, then the
  /// text's year, then the day, then the parsha; and there, a speaker's
  /// together, by the time he taught it, and a series' in its own order.
  int compare(int a, int b) {
    final (ka, kb) = (_key(a), _key(b));
    for (var i = 0; i < ka.length; i++) {
      if (ka[i] != kb[i]) return ka[i].compareTo(kb[i]);
    }
    return a.compareTo(b);
  }

  final _keys = <int, List<int>>{};
  late final _groupAt = {
    for (final (i, g) in catalog.groups.indexed)
      for (final (j, r) in g.recordings.indexed) r.index: (i, j),
  };

  static const _last = 1 << 30;

  List<int> _key(int row) => _keys[row] ??= () {
    final r = catalog.recordings[row];
    var text = _last;
    var year = _last;
    var day = _last;
    var parsha = _last;
    for (final s in r.subjects) {
      final rank = _rank[s]!;
      switch (s.facet) {
        case 'work' || 'section' || 'piece' || 'rebbe':
          text = math.min(text, rank);
        case 'year':
          year = math.min(year, rank);
        case 'calendar':
          day = math.min(day, rank);
        case 'parsha' || 'chumash':
          parsha = math.min(parsha, rank);
      }
    }
    final (group, place) = _groupAt[row] ?? (_last, r.part ?? 0);
    return [
      text,
      year,
      day,
      parsha,
      r.speaker?.id ?? _last,
      r.round?.order ?? _last,
      group,
      place,
    ];
  }();
}
