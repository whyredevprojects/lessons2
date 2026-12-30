import 'package:chassidus_archive_data/chassidus_archive_data.dart';

import 'catalog_index.dart';
import 'scope.dart';

/// A line of a page.
sealed class Entry {
  const Entry();
}

/// Another page, of [count] classes.
final class FolderEntry extends Entry {
  const FolderEntry(this.id, this.name, this.count, {this.isName = true});

  /// A [Scope.id].
  final String id;
  final Bilingual name;
  final int count;

  /// Whether [name] is one that listeners may know better in Hebrew, rather
  /// than the app's own words.
  final bool isName;
}

final class SeriesEntry extends Entry {
  const SeriesEntry(this.group, this.rows);

  final RecordingGroup group;

  /// Its classes that the tree has, in its order.
  final List<int> rows;
}

final class ClassEntry extends Entry {
  const ClassEntry(this.row);

  final int row;
}

/// The archive as pages, each small enough to look through: the classes that
/// pass a filter, by speaker, by sefer down to its chapters, by day, and so
/// on, one inside the other.
///
/// Nothing is stored: a page is worked out from the catalog when it is
/// opened, and split only as far as its classes need.
class ArchiveTree {
  ArchiveTree(
    this.index, {
    bool Function(Recording)? where,
    this.inHebrew = false,
  }) : _in = [for (final r in index.catalog.recordings) where?.call(r) ?? true];

  final CatalogIndex index;

  /// Whether its names are read in Hebrew, where the order goes by them.
  final bool inHebrew;
  final List<bool> _in;
  final _pages = <String, List<Entry>>{};

  /// A page with no more than this many lines needs no folders.
  static const _short = 25;

  /// The longest list: past it, it is split by whatever can split it.
  static const _long = 200;

  /// Of one subject's classes, more than this are listed by speaker.
  static const _manySpeakers = 60;

  /// A speaker with fewer classes is listed apart, and one with a single class
  /// apart from those too: imports keep adding speakers of one class.
  static const _few = 10;

  /// Of what a speaker taught more than once, more classes than this are listed
  /// by the time he taught it.
  static const _oneRound = 10;

  static const facets = {
    'work': Bilingual('Seforim', 'ספרים'),
    'parsha': Bilingual('Parsha', 'פרשת השבוע'),
    'calendar': Bilingual('Calendar', 'לוח השנה'),
    'topic': Bilingual('Topics', 'נושאים'),
    'person': Bilingual('People', 'אישים'),
    'genre': Bilingual('Kinds of classes', 'סוגי שיעורים'),
    'year': Bilingual('Years', 'שנים'),
  };

  /// The home page: the Rebbe, then the ways into the archive.
  late final List<FolderEntry> home = [
    if (rebbeId case final id?)
      FolderEntry(id, index.speaker[scope(id)!.speaker]!.name, count(id)),
    FolderEntry(
      Scope.speakersPart,
      const Bilingual('Speakers', 'מגידי שיעור'),
      count(Scope.speakersPart),
    ),
    for (final MapEntry(key: facet, value: name) in facets.entries)
      if (Scope.facetId(facet) case final id) FolderEntry(id, name, count(id)),
  ].where((e) => e.count > 0).toList();

  Scope? scope(String id) => Scope.parse(id, index);

  int count(String id) => switch (scope(id)) {
    final s? => rowsOf(s).length,
    null => 0,
  };

  Recording recording(int row) => index.catalog.recordings[row];

  /// Every class on [scope]'s page and the pages under it.
  List<int> rowsOf(Scope scope) {
    final page = scope.page;
    if (page != null) {
      return [
        for (final e in entries(scope))
          ...switch (e) {
            ClassEntry(:final row) => [row],
            SeriesEntry(:final rows) => rows,
            FolderEntry() => const <int>[],
          },
      ];
    }
    if (scope.isOfFew && !scope.isSpeakers) {
      final all = rowsOf(_up(scope));
      final counts = _bySpeakerId(all);
      return [
        for (final row in all)
          if (_apart(recording(row).speaker, counts) == scope.last) row,
      ];
    }
    List<int> rows;
    var subjects = scope.subjects;
    if (!scope.anySpeaker) {
      rows = index.rowsOfSpeaker(scope.speaker);
    } else if (scope.isSpeakers) {
      rows = [
        for (final s in index.catalog.speakers)
          if (!s.isRebbe &&
              (scope.last == Scope.speakersPart || _viewOf(s) == scope.last))
            ...index.rowsOfSpeaker(s.id),
        if (scope.last == Scope.speakersPart) ...index.rowsOfSpeaker(null),
      ];
    } else if (subjects.isNotEmpty) {
      final smallest = subjects.reduce(
        (a, b) => index.rowsOfSubject(a).length <= index.rowsOfSubject(b).length
            ? a
            : b,
      );
      rows = index.rowsOfSubject(smallest);
      subjects = [
        for (final s in subjects)
          if (!identical(s, smallest)) s,
      ];
    } else {
      rows = {
        for (final s in _facetOf(scope) ?? const <Subject>{})
          ...index.rowsOfSubject(s),
      }.toList()..sort();
    }
    final roots = _facetOf(scope);
    final structure = switch (scope.baseOf(Scope.rest)) {
      final id? => _structure(this.scope(id)!.subject),
      null => null,
    };
    final series = switch (scope.baseOf(Scope.series)) {
      final id? => {for (final g in _spanning(this.scope(id)!)) ...g.rows},
      null => null,
    };
    return [
      for (final row in rows)
        if (_in[row] &&
            subjects.every((s) => index.isUnder(recording(row), s)) &&
            (scope.round == null ||
                _isOf(recording(row), scope.subject!, scope.round!)) &&
            (series == null || series.contains(row)) &&
            (structure == null ||
                !structure.any((s) => index.isUnder(recording(row), s))) &&
            (roots == null ||
                index.subjectsOf(recording(row)).any(roots.contains)))
          row,
    ];
  }

  /// The subjects a facet's page is of; null for another page.
  Set<Subject>? _facetOf(Scope scope) {
    final facet = scope.facet;
    if (facet == null) return null;
    final decade = scope.decade;
    return {
      for (final s in _roots(facet))
        if (decade == null || _decadeOf(s) == decade) s,
    };
  }

  /// [scope]'s page, top to bottom.
  List<Entry> entries(Scope scope) => _pages[scope.id] ??= _build(scope);

  /// The page above [scope]; null when that is the home page, as it is for
  /// the Rebbe, who is not among the speakers.
  Scope? above(Scope scope) {
    if (scope.parts.length == 1) {
      switch (index.speaker[scope.speaker]?.role) {
        case SpeakerRole.rebbe:
          return null;
        case SpeakerRole.rebbeCollection:
          return this.scope(rebbeId!);
        case SpeakerRole.teacher:
          if (_viewOf(index.speaker[scope.speaker]!) case final view?) {
            return this.scope(this.scope(Scope.speakersPart)!.view(view));
          }
        default:
      }
    }
    final id = scope.parentId;
    final up = id == null ? null : this.scope(id);
    // A maamar can be listed on the sefer's page or on the page of what is
    // in none of its parts.
    if (up != null &&
        scope.last == scope.subject?.id &&
        scope.subject?.facet == 'piece' &&
        !_lists(up, scope.id)) {
      final rest = this.scope(up.view(Scope.rest))!;
      if (_lists(rest, scope.id)) return rest;
    }
    // Many years are listed by their decades.
    if (up?.facet == 'year' && up!.decade == null && scope.decade == null) {
      final decade = up.ofDecade(_decadeOf(scope.subject!));
      if (_lists(up, decade)) return this.scope(decade);
    }
    return up;
  }

  bool _lists(Scope page, String id) =>
      entries(page).any((e) => e is FolderEntry && e.id == id);

  /// The Rebbe's own page.
  late final String? rebbeId = switch (index.catalog.speakers
      .where((s) => s.role == SpeakerRole.rebbe)
      .firstOrNull) {
    final s? => Scope.speakerId(s.id),
    null => null,
  };

  Scope _up(Scope scope) => this.scope(scope.parentId!)!;

  List<Entry> _build(Scope scope) {
    if (scope.isSpeakers) return _speakersPage(scope);
    if (scope.page case final page?) {
      final all = _pool(rowsOf(_up(scope)));
      return all.skip((page - 1) * _long).take(_long).toList();
    }
    final rows = rowsOf(scope);
    if (scope.last == Scope.teachers) {
      return _bySpeaker(_up(scope), rows, on: scope);
    }
    if (scope.isOfFew) return _bySpeaker(scope, rows);
    if (scope.last == Scope.series) return _series(scope, rows);
    if (scope.facet case final facet?) return _facetPage(scope, facet, rows);

    final subject = scope.subject;
    if (subject != null && _isWhole(scope, subject, rows)) {
      final rounds = _rounds(scope, subject, rows);
      if (rounds.lines.isNotEmpty) {
        final rest = _pool(rounds.rest);
        return [
          ...rounds.lines,
          if (rest.length <= _short)
            ...rest
          else
            ..._subjectPage(scope, subject, rounds.rest),
        ];
      }
    }
    final pool = _pool(rows);
    if (pool.length <= _short || scope.round != null) return pool;
    if (subject == null) {
      return scope.last == Scope.rest
          ? _classes(scope, rows)
          : _speakerPage(scope, rows);
    }
    return _subjectPage(scope, subject, rows);
  }

  // Speakers.

  /// The view that lists a speaker of [count] classes apart from those of
  /// more; null for none.
  static String? _viewFor(int count) => switch (count) {
    <= 1 => Scope.oneClass,
    < _few => Scope.fewClasses,
    _ => null,
  };

  /// The view of the speakers' page that lists [s]; null for the page itself.
  String? _viewOf(Speaker s) => _viewFor(_countOf(s.id));

  /// The same on another page, of [counts] classes by speaker. Only teachers
  /// are listed apart.
  static String? _apart(Speaker? s, Map<int?, int> counts) =>
      s?.role == SpeakerRole.teacher ? _viewFor(counts[s!.id]!) : null;

  Map<int?, int> _bySpeakerId(List<int> rows) {
    final counts = <int?, int>{};
    for (final r in rows) {
      final id = recording(r).speaker?.id;
      counts[id] = (counts[id] ?? 0) + 1;
    }
    return counts;
  }

  /// On [page], the ways to the teachers it lists apart, given how many
  /// classes each of its teachers has there.
  List<Entry> _fewFolders(Scope page, Iterable<int> counts) {
    final few = counts.where((n) => _viewFor(n) == Scope.fewClasses).toList();
    final one = counts.where((n) => _viewFor(n) == Scope.oneClass).length;
    return [
      if (few.isNotEmpty)
        FolderEntry(
          page.view(Scope.fewClasses),
          Bilingual(
            few.length == 1 ? '1 more speaker' : '${few.length} more speakers',
            few.length == 1
                ? 'עוד מגיד שיעור אחד'
                : 'עוד ${few.length} מגידי שיעור',
          ),
          few.fold(0, (sum, n) => sum + n),
          isName: false,
        ),
      if (one > 0)
        FolderEntry(
          page.view(Scope.oneClass),
          Bilingual(
            one == 1
                ? '1 speaker with one class'
                : '$one speakers with one class each',
            one == 1
                ? 'מגיד שיעור אחד עם שיעור אחד'
                : '$one מגידי שיעור עם שיעור אחד כל אחד',
          ),
          one,
          isName: false,
        ),
    ];
  }

  /// By name, apart from the title before it, for speakers of as many classes.
  String _speakerKey(Speaker s) =>
      ((inHebrew ? s.name.he ?? s.name.en : s.name.en ?? s.name.he) ?? '')
          .toLowerCase()
          .replaceFirst(RegExp("^(rabbi|reb|הרב|ר'|ר׳) "), '');

  int _countOf(int? speaker) =>
      index.rowsOfSpeaker(speaker).where((r) => _in[r]).length;

  /// The Rebbe is not one of them: his page is on the home page.
  List<Entry> _speakersPage(Scope scope) {
    final teachers = [
      for (final s in index.catalog.speakers)
        if (s.role == SpeakerRole.teacher && _countOf(s.id) > 0) s,
    ];
    final counts = {for (final s in teachers) s: _countOf(s.id)};
    final keys = {for (final s in teachers) s: _speakerKey(s)};
    teachers.sort((a, b) {
      final byCount = counts[b]!.compareTo(counts[a]!);
      return byCount != 0 ? byCount : keys[a]!.compareTo(keys[b]!);
    });
    Iterable<Speaker> listedOn(String? view) =>
        teachers.where((s) => _viewFor(counts[s]!) == view);
    List<Entry> folders(Iterable<Speaker> speakers) => [
      for (final s in speakers)
        FolderEntry(Scope.speakerId(s.id), s.name, _countOf(s.id)),
    ];
    if (scope.last != Scope.speakersPart) return folders(listedOn(scope.last));
    return [
      ...folders(listedOn(null)),
      ..._fewFolders(scope, counts.values),
      ...folders(
        index.catalog.speakers.where(
          (s) => s.role == SpeakerRole.collection && _countOf(s.id) > 0,
        ),
      ),
      if (_countOf(null) > 0)
        FolderEntry(
          Scope.notListed,
          unknownSpeaker,
          _countOf(null),
          isName: false,
        ),
    ];
  }

  static const unknownSpeaker = Bilingual(
    'Speaker not listed',
    'מגיד השיעור לא צוין',
  );

  List<Entry> _speakerPage(Scope scope, List<int> rows) {
    final counts = _counts(rows);
    final loose = [
      for (final r in rows)
        if (recording(r).subjects.isEmpty) r,
    ];
    final tooMany = _pool(loose).length > _long;
    return [
      // The program that reads his sichos is part of what the Rebbe said.
      if (index.speaker[scope.speaker]?.role == SpeakerRole.rebbe)
        for (final s in index.catalog.speakers)
          if (s.role == SpeakerRole.rebbeCollection && _countOf(s.id) > 0)
            FolderEntry(Scope.speakerId(s.id), s.name, _countOf(s.id)),
      ..._sefarim(scope, counts, rows, mostFirst: true),
      for (final f in facets.keys.skip(1))
        if (_roots(f).any(counts.containsKey))
          if (scope.view(Scope.facetId(f)) case final id)
            FolderEntry(id, facets[f]!, count(id)),
      ..._spanningEntries(scope),
      if (tooMany)
        FolderEntry(
          scope.view(Scope.rest),
          const Bilingual('Other classes', 'שיעורים נוספים'),
          loose.length,
          isName: false,
        )
      else
        ..._classes(scope, loose),
    ];
  }

  /// [scope]'s classes by speaker, as listed [on] its page or a view of it. In
  /// a long list the teachers of few classes are apart, on pages of their own.
  List<Entry> _bySpeaker(Scope scope, List<int> rows, {Scope? on}) {
    final page = on ?? scope;
    final counts = _bySpeakerId(rows);
    final split = counts.length > _long && !page.isOfFew;
    bool isApart(int? id) => split && _apart(index.speaker[id], counts) != null;
    // The Rebbe first and apart, then who teaches the most.
    int rank(int? id) => id == null
        ? 3
        : switch (index.speaker[id]!.role) {
            SpeakerRole.rebbe || SpeakerRole.rebbeCollection => 0,
            SpeakerRole.teacher => 1,
            SpeakerRole.collection => 2,
          };
    final keys = {
      for (final id in counts.keys)
        id: switch (index.speaker[id]) {
          final s? => _speakerKey(s),
          null => '',
        },
    };
    final ids = counts.keys.toList()
      ..sort((a, b) {
        final byRank = rank(a).compareTo(rank(b));
        if (byRank != 0) return byRank;
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0 ? byCount : keys[a]!.compareTo(keys[b]!);
      });
    List<Entry> folders(bool Function(int? id) where) => [
      for (final id in ids.where(where))
        FolderEntry(
          scope.by(id),
          index.speaker[id]?.name ?? unknownSpeaker,
          counts[id]!,
          isName: id != null,
        ),
    ];
    return [
      ...folders((id) => rank(id) < 2 && !isApart(id)),
      if (split)
        ..._fewFolders(page, [
          for (final id in ids)
            if (rank(id) == 1) counts[id]!,
        ]),
      ...folders((id) => rank(id) >= 2),
    ];
  }

  // Subjects.

  /// The subjects that head a facet.
  List<Subject> _roots(String facet) => [
    for (final s in index.children[null] ?? const <Subject>[])
      if (s.facet == facet ||
          facet == 'work' && s.facet == 'rebbe' ||
          facet == 'parsha' && s.facet == 'chumash')
        s,
  ];

  static int _decadeOf(Subject year) =>
      (int.tryParse(year.id.split(':').last) ?? 0) ~/ 10;

  /// The parts [s] is made of; the pieces in it (a maamar, a sicha) are what
  /// is taught in it, and are listed with its classes.
  List<Subject> _structure(Subject? s) => [
    for (final c in index.children[s] ?? const <Subject>[])
      if (c.facet != 'piece') c,
  ];

  Map<Subject, int> _counts(List<int> rows) {
    final counts = <Subject, int>{};
    for (final r in rows) {
      for (final s in index.subjectsOf(recording(r))) {
        counts[s] = (counts[s] ?? 0) + 1;
      }
    }
    return counts;
  }

  List<Entry> _facetPage(Scope scope, String facet, List<int> rows) {
    final counts = _counts(rows);
    if (facet == 'work') return _sefarim(scope, counts, rows);
    final all = [
      for (final s in _roots(facet))
        if (counts.containsKey(s)) s,
    ];
    if (facet == 'year') {
      final decade = scope.decade;
      if (decade != null) {
        return _folders(
          scope,
          all.where((y) => _decadeOf(y) == decade),
          counts,
        );
      }
      if (all.length > 40) return _decades(scope, all);
    }
    // The catalog has these by their Hebrew names.
    if (facet == 'topic' || facet == 'person') {
      String key(Subject s) => inHebrew
          ? s.name.he ?? '\u{10FFFF}${s.name.en}'
          : (s.name.en ?? '\u{10FFFF}${s.name.he}').toLowerCase().replaceFirst(
              RegExp('^(the|a) '),
              '',
            );
      all.sort((a, b) => key(a).compareTo(key(b)));
    }
    return _folders(scope, all, counts);
  }

  List<Entry> _folders(
    Scope scope,
    Iterable<Subject> subjects,
    Map<Subject, int> counts,
  ) => [
    for (final s in subjects)
      if (counts[s] case final n?) FolderEntry(scope.down(s), s.short, n),
  ];

  List<Entry> _decades(Scope scope, List<Subject> years) => [
    for (final d in {for (final y in years) _decadeOf(y)}.toList()..sort())
      if (scope.ofDecade(d) case final id)
        FolderEntry(id, Bilingual('${d}0–${d}9', null), count(id)),
  ];

  /// The sefarim of all the Rebbeim at once, then what each said that is in
  /// none of them.
  List<Entry> _sefarim(
    Scope scope,
    Map<Subject, int> counts,
    List<int> rows, {
    bool mostFirst = false,
  }) {
    // From the page of all the sefarim to one of them, or from a page of
    // something else to what of it is on one of them.
    final to = scope.facet == null ? scope.and : scope.down;
    final works = <Subject>[];
    final others = <Entry>[];
    for (final root in _roots('work')) {
      if (root.facet == 'work') {
        works.add(root);
        continue;
      }
      if (!counts.containsKey(root)) continue;
      works.addAll(_structure(root));
      final id = this.scope(to(root))!.view(Scope.rest);
      final n = count(id);
      if (n > 0) {
        others.add(
          FolderEntry(
            id,
            Bilingual(
              '${root.name.text}: other maamarim and sichos',
              '${root.name.he ?? root.name.text}: מאמרים ושיחות נוספים',
            ),
            n,
            isName: false,
          ),
        );
      }
    }
    works.removeWhere((w) => !counts.containsKey(w));
    if (mostFirst) works.sort((a, b) => counts[b]!.compareTo(counts[a]!));
    return [
      for (final w in works) FolderEntry(to(w), w.short, counts[w]!),
      ...others,
    ];
  }

  List<Entry> _subjectPage(Scope scope, Subject subject, List<int> rows) {
    final counts = _counts(rows);
    final parts = scope.last == Scope.rest
        ? const <Subject>[]
        : [
            for (final s in _structure(subject))
              if (counts.containsKey(s)) s,
          ];
    if (parts.isEmpty) {
      final pieces = [
        for (final s in index.children[subject] ?? const <Subject>[])
          if (s.facet == 'piece' && counts.containsKey(s)) s,
      ];
      return [
        // Each with all its classes, also those filed under a part as well.
        for (final s in pieces)
          if (scope.down(s) case final id) FolderEntry(id, s.short, count(id)),
        ..._classes(scope, [
          for (final r in rows)
            if (!pieces.any((s) => index.isUnder(recording(r), s))) r,
        ]),
      ];
    }
    final rest = [
      for (final r in rows)
        if (!parts.any((s) => index.isUnder(recording(r), s))) r,
    ];
    final loose = _pool(rest);
    final speakers = {for (final r in rows) recording(r).speaker?.id};
    return [
      if (scope.anySpeaker && speakers.length > 1)
        FolderEntry(
          scope.view(Scope.teachers),
          const Bilingual('By speaker', 'לפי מגיד השיעור'),
          rows.length,
          isName: false,
        ),
      ..._folders(scope, parts, counts),
      ..._spanningEntries(scope),
      if (loose.length <= _short)
        ...loose
      else
        FolderEntry(
          scope.view(Scope.rest),
          const Bilingual('Not in one part of it', 'שיעורים שאינם על חלק אחד'),
          rest.length,
          isName: false,
        ),
    ];
  }

  // Rounds.

  /// Whether all of [scope]'s classes are on [subject] itself and not on its
  /// parts, which split them better than rounds do.
  bool _isWhole(Scope scope, Subject subject, List<int> rows) {
    if (scope.last == Scope.rest) return !scope.anySpeaker;
    if (scope.last != subject.id) return false;
    final parts = _structure(subject).toSet();
    return !rows.any((r) => index.subjectsOf(recording(r)).any(parts.contains));
  }

  static bool _isOf(Recording r, Subject about, String round) =>
      r.round?.about == about && r.round!.id == round;

  /// What the speakers of [rows] taught [subject] in, for those whose classes
  /// on it are too many, or in series too mixed, to be told apart in one list:
  /// on such a speaker's page a line for each time he taught it, on everyone's
  /// a line for him. The rest are the classes on none of the [lines].
  ({List<Entry> lines, List<int> rest}) _rounds(
    Scope scope,
    Subject subject,
    List<int> rows,
  ) {
    final bySpeaker = <int?, List<int>>{};
    for (final r in rows) {
      (bySpeaker[recording(r).speaker?.id] ??= []).add(r);
    }
    final split = {
      for (final MapEntry(key: id, value: his) in bySpeaker.entries)
        if (_hasRounds(subject, his)) id,
    };
    if (scope.anySpeaker) {
      final most = split.toList()
        ..sort((a, b) => bySpeaker[b]!.length.compareTo(bySpeaker[a]!.length));
      return (
        lines: [
          for (final id in most)
            FolderEntry(
              scope.by(id),
              index.speaker[id]!.name,
              bySpeaker[id]!.length,
            ),
        ],
        rest: [
          for (final r in rows)
            if (!split.contains(recording(r).speaker?.id)) r,
        ],
      );
    }
    if (split.isEmpty) return (lines: const [], rest: rows);
    final byRound = <Round, List<int>>{};
    final rest = <int>[];
    for (final r in rows) {
      final round = recording(r).round;
      if (round?.about == subject) {
        (byRound[round!] ??= []).add(r);
      } else {
        rest.add(r);
      }
    }
    final rounds = byRound.keys.toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    return (
      lines: [
        for (final round in rounds)
          if (byRound[round]! case [final only])
            ClassEntry(only)
          else
            FolderEntry(
              scope.ofRound(round),
              round.name,
              byRound[round]!.length,
              isName: false,
            ),
      ],
      rest: rest,
    );
  }

  /// Whether one speaker's [rows] on [subject] are listed by round: there are
  /// two or more, and many classes, or a series of several rounds, which as one
  /// line would say nothing of them.
  bool _hasRounds(Subject subject, List<int> rows) {
    final rounds = <Round>{};
    final ofGroup = <RecordingGroup, Round>{};
    var mixed = false;
    for (final row in rows) {
      final r = recording(row);
      final round = r.round;
      if (round?.about != subject) continue;
      rounds.add(round!);
      if (r.group case final group?) {
        mixed |= !identical(ofGroup.putIfAbsent(group, () => round), round);
      }
    }
    return rounds.length > 1 && (rows.length > _oneRound || mixed);
  }

  // Classes.

  /// [rows] as lines: a series that is all here is one of them.
  List<Entry> _pool(List<int> rows) {
    final here = rows.toSet();
    final done = <RecordingGroup, bool>{};
    final sorted = rows.toList()..sort(index.compare);
    return [
      for (final row in sorted)
        if (recording(row).group case final group?)
          if (done[group] case final whole?)
            if (!whole) ClassEntry(row) else ...const <Entry>[]
          else if (_seriesIn(group, here) case final series?) ...[
            if (_note(done, group, true)) series,
          ] else ...[if (_note(done, group, false)) ClassEntry(row)]
        else
          ClassEntry(row),
    ];
  }

  static bool _note(Map<RecordingGroup, bool> to, RecordingGroup g, bool v) {
    to[g] = v;
    return true;
  }

  /// The classes of [group] that pass the filter.
  List<int> rowsOfGroup(RecordingGroup group) => [
    for (final r in group.recordings)
      if (_in[r.index]) r.index,
  ];

  /// Every class on [scope]'s page and the pages under it, each once, in the
  /// order the lists have them, a series' together.
  List<int> inOrder(Scope scope) => [
    for (final e in _pool(rowsOf(scope)))
      ...switch (e) {
        ClassEntry(:final row) => [row],
        SeriesEntry(:final rows) => rows,
        FolderEntry() => const <int>[],
      },
  ];

  SeriesEntry? _seriesIn(RecordingGroup group, Set<int> here) {
    final rows = rowsOfGroup(group);
    return rows.length > 1 && rows.every(here.contains)
        ? SeriesEntry(group, rows)
        : null;
  }

  /// The series all in [scope] that no one page under it has whole.
  List<SeriesEntry> _spanning(Scope scope) {
    final here = rowsOf(scope).toSet();
    final parts = _structure(scope.subject);
    return [
      for (final g in {for (final r in here) ?recording(r).group})
        if (_seriesIn(g, here) case final s?)
          if (scope.subject == null
              ? s.rows.any((r) => recording(r).subjects.isNotEmpty)
              : s.rows.any(
                      (r) => parts.any((p) => index.isUnder(recording(r), p)),
                    ) &&
                    !parts.any(
                      (p) =>
                          s.rows.every((r) => index.isUnder(recording(r), p)),
                    ))
            s,
    ]..sort((a, b) => index.compare(a.rows.first, b.rows.first));
  }

  List<Entry> _spanningEntries(Scope scope) {
    final series = _spanning(scope);
    if (series.length <= 8 || scope.baseOf(Scope.series) != null) return series;
    return [
      FolderEntry(
        scope.view(Scope.series),
        const Bilingual('Series', 'סדרות'),
        series.fold(0, (n, s) => n + s.rows.length),
      ),
    ];
  }

  List<Entry> _series(Scope scope, List<int> rows) {
    final series = _spanning(_up(scope));
    return series.length <= _long ? series : _classes(scope, rows);
  }

  /// The classes [scope]'s page lists itself, split when they are too many.
  List<Entry> _classes(Scope scope, List<int> rows) {
    final pool = _pool(rows);
    final limit = scope.anySpeaker ? _manySpeakers : _long;
    if (pool.length <= limit) return pool;
    if (scope.anySpeaker) {
      final speakers = {for (final r in rows) recording(r).speaker?.id};
      if (speakers.length > 1) {
        // A series of several speakers is whole on no speaker's page.
        final shared = [
          for (final e in pool)
            if (e is SeriesEntry &&
                {for (final r in e.rows) recording(r).speaker?.id}.length > 1)
              e,
        ];
        return [
          if (shared.length <= _short) ...shared,
          ..._bySpeaker(scope, rowsOf(scope)),
        ];
      }
      if (pool.length <= _long) return pool;
    }
    if (rows.length == rowsOf(scope).length) {
      final counts = _counts(rows);
      final used = {for (final s in scope.subjects) s.facet};
      ({String facet, List<Subject> roots, int covered})? best;
      for (final f in ['work', 'calendar', 'parsha', 'year', 'topic']) {
        if (used.contains(f) ||
            f == 'work' && used.any({'rebbe', 'section', 'piece'}.contains)) {
          continue;
        }
        final roots = [
          for (final s in _roots(f))
            if (counts.containsKey(s)) s,
        ];
        if (roots.length < 2) continue;
        final set = roots.toSet();
        final covered = rows
            .where((r) => index.subjectsOf(recording(r)).any(set.contains))
            .length;
        if (covered > rows.length ~/ 2 && covered > (best?.covered ?? 0)) {
          best = (facet: f, roots: roots, covered: covered);
        }
      }
      if (best != null) {
        final set = best.roots.toSet();
        final left = _pool([
          for (final r in rows)
            if (!index.subjectsOf(recording(r)).any(set.contains)) r,
        ]);
        if (left.length <= _long) {
          return [
            if (best.facet == 'work')
              ..._sefarim(scope, counts, rows)
            else
              for (final s in best.roots)
                FolderEntry(scope.and(s), s.name, counts[s]!),
            ...left,
          ];
        }
      }
      return [
        for (var p = 1; (p - 1) * _long < pool.length; p++)
          if (scope.ofPage(p) case final id)
            FolderEntry(
              id,
              Bilingual(
                '${(p - 1) * _long + 1}–${(p * _long).clamp(0, pool.length)}',
                null,
              ),
              count(id),
            ),
      ];
    }
    return pool;
  }

  // Finding a class.

  /// The page that lists [row] (or [group]), reached from its speaker's. For
  /// a series that no page has whole, the one that lists its first class; and
  /// when the search finds none, the speaker's own.
  String pageOf(int row, {RecordingGroup? group}) =>
      _search(row, group) ??
      (group == null ? null : _search(row, null)) ??
      Scope.speakerId(recording(row).speaker?.id);

  String? _search(int row, RecordingGroup? group) {
    final needed = group == null ? [row] : rowsOfGroup(group);
    final tried = <String>{};
    String? search(Scope at) {
      if (!tried.add(at.id) || tried.length > 60) return null;
      final page = entries(at);
      if (page.any(
        (e) => switch (e) {
          ClassEntry(row: final listed) => group == null && listed == row,
          SeriesEntry(group: final listed) => identical(listed, group),
          FolderEntry() => false,
        },
      )) {
        return at.id;
      }
      for (final e in page.whereType<FolderEntry>()) {
        final under = scope(e.id)!;
        if (e.count >= needed.length &&
            under.speaker == at.speaker &&
            under.anySpeaker == at.anySpeaker &&
            under.last != Scope.teachers &&
            !under.isOfFew &&
            rowsOf(under).toSet().containsAll(needed)) {
          final found = search(under);
          if (found != null) return found;
        }
      }
      return null;
    }

    final r = recording(row);
    for (final start in [
      Scope.speakerId(r.speaker?.id),
      // Of several speakers: from what it is about.
      if (group != null)
        for (final s in index.subjectsOf(r))
          if (s.facet != 'rebbe') s.id,
    ]) {
      final found = search(scope(start)!);
      if (found != null) return found;
    }
    return null;
  }
}
