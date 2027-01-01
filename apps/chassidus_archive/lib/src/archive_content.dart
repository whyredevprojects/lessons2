import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:data_models/data_models.dart';
import 'package:l10n/l10n.dart';

import 'archive_tree.dart';
import 'catalog_index.dart';
import 'scope.dart';

/// The archive's pages as the core's content tree: a page is a
/// [NavigationTag], a series or a class in parts is a [Series].
///
/// The lists leave out the classes in the languages [hidden], and folders are
/// named in the interface's language ([words]). What is opened by itself
/// (a favorite, a download, a link) is found whatever they are, and a page
/// with nothing in them shows what it has.
class ArchiveContent implements ContentDataSource {
  ArchiveContent(
    this.index,
    this._seen, {
    required this.words,
    this.hidden = const {},
  }) : _all = _seen._treeIn(index, inHebrew: words.isHebrew) {
    _tree = hidden.isEmpty
        ? _all
        : ArchiveTree(
            index,
            where: (r) => !hidden.contains(r.language?.code),
            inHebrew: words.isHebrew,
          );
  }

  final CatalogIndex index;
  final AppLocalizations words;

  /// By code.
  final Set<String> hidden;
  final PagesSeen _seen;
  final ArchiveTree _all;
  late final ArchiveTree _tree;

  /// The tree that shows [scope]'s page.
  ArchiveTree _treeOf(Scope scope) =>
      identical(_tree, _all) || _tree.rowsOf(scope).isNotEmpty ? _tree : _all;

  Scope _scope(String id) =>
      _all.scope(id) ??
      (throw ContentNotFoundException(kind: 'navigationTag', id: id));

  @override
  Future<HomeData> getHomeData() async => HomeData(
    topLevelItems: [
      for (final e in _tree.home)
        TopLevelItem(
          id: 'top_${e.id}',
          title: _title(e.name),
          target: TopLevelTarget.navigationTag(e.id),
        ),
    ],
  );

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) async {
    if (target is! NavigationTagUserTarget) {
      throw ArgumentError('Only navigation tags have children: $target');
    }
    final scope = _scope(target.id);
    final tree = _treeOf(scope);
    return [
      for (final (i, entry) in tree.entries(scope).indexed)
        switch (entry) {
          FolderEntry(:final id, :final name, :final count, :final isName) =>
            NavigationChild.subTag(
              NavigationTag(
                id: id,
                title: _title(name),
                description: joinIsolated([
                  words.classCount(count),
                  // The other name, for whoever knows it by that.
                  if (!words.isHebrew && isName && name.en != null) ?name.he,
                ]),
                parentId: scope.id,
                displayOrder: i,
              ),
            ),
          SeriesEntry(:final group) => NavigationChild.series(
            _series(group, from: scope.id, tree: tree, order: i),
          ),
          ClassEntry(:final row) => NavigationChild.lecture(
            _lecture(row, from: scope.id, order: i),
          ),
        },
    ];
  }

  @override
  Future<NavigationTag> getNavigationTag(String id) async {
    final scope = _scope(id);
    return NavigationTag(
      id: id,
      title: _title(_name(scope)),
      parentId: _treeOf(scope).above(scope)?.id,
    );
  }

  Bilingual _name(Scope scope) {
    if (scope.last == scope.subject?.id) return scope.subject!.short;
    if (scope.decade case final d?) return Bilingual('${d}0–${d}9', null);
    if (scope.page case final p?) return Bilingual('Page $p', 'עמוד $p');
    if (scope.last == Scope.facetId(scope.facet ?? '')) {
      return ArchiveTree.facets[scope.facet]!;
    }
    if (scope.round case final round?) {
      return index.round(scope.speaker, scope.subject!, round)!.name;
    }
    return switch (scope.last) {
      Scope.speakersPart => const Bilingual('Speakers', 'מגידי שיעור'),
      Scope.fewClasses => const Bilingual('More speakers', 'עוד מגידי שיעור'),
      Scope.oneClass => const Bilingual(
        'Speakers with one class',
        'מגידי שיעור עם שיעור אחד',
      ),
      Scope.teachers => const Bilingual('By speaker', 'לפי מגיד השיעור'),
      Scope.series => const Bilingual('Series', 'סדרות'),
      Scope.rest => const Bilingual('Other classes', 'שיעורים נוספים'),
      _ => index.speaker[scope.speaker]?.name ?? ArchiveTree.unknownSpeaker,
    };
  }

  String _title(Bilingual name) => directed(name.of(words));

  // Classes.

  /// The classes [getSeries] has: those the lists show of it, or all of it
  /// when they show none.
  List<int> _rows(RecordingGroup group, [ArchiveTree? tree]) {
    final rows = (tree ?? _tree).rowsOfGroup(group);
    return rows.isEmpty ? _all.rowsOfGroup(group) : rows;
  }

  Series _series(
    RecordingGroup group, {
    required String? from,
    ArchiveTree? tree,
    int order = 0,
  }) {
    if (from != null) _seen.of[group.id] = from;
    final rows = _rows(group, tree);
    final speakers = {
      for (final r in rows) index.catalog.recordings[r].speaker,
    };
    return Series(
      id: group.id,
      title: directed(group.title),
      description: speakers.length == 1 && speakers.single != null
          ? _title(speakers.single!.name)
          : null,
      lectureRefs: [for (final r in rows) index.catalog.recordings[r].id],
      parentId: from,
      displayOrder: order,
    );
  }

  Lecture _lecture(int row, {required String? from, int order = 0}) {
    final r = index.catalog.recordings[row];
    if (from != null) _seen.of[r.id] = from;
    return Lecture(
      id: r.id,
      title: directed(r.title),
      subtitle: _subtitle(r),
      durationSeconds: (r.duration ?? Duration.zero).inMilliseconds / 1000,
      representations: [
        MediaRepresentation(
          id: '${r.id}_audio',
          url: r.audioUrl,
          type: 'audio',
        ),
      ],
      resources: [
        if (r.sourceUrl case final url?)
          Resource(
            id: '${r.id}_source',
            title: words.pick(
              en: 'This class at ${Uri.parse(url).host}',
              he: 'השיעור באתר ${ltr(Uri.parse(url).host)}',
            ),
            url: url,
          ),
      ],
      parentId: from,
      displayOrder: order,
    );
  }

  String? _subtitle(Recording r) {
    final parts = [
      if (r.speaker case final s?) s.name.of(words),
      if (r.language case final l?) words.languageName(l.code),
    ];
    return parts.isEmpty ? null : joinIsolated(parts);
  }

  /// The class at [row] of the catalog, for a list that is no page of the
  /// tree (a search): it is then where [getLecture] says.
  Lecture lectureAt(int row) => _lecture(row, from: _parentOf(row));

  @override
  Future<Lecture> getLecture(String lectureId) async {
    final row = index.rowOf(lectureId);
    if (row == null) {
      throw ContentNotFoundException(kind: 'lecture', id: lectureId);
    }
    return _lecture(row, from: _parentOf(row));
  }

  /// Where the class at [row] is played from: the page it was last listed on,
  /// else its series, else a page that lists it.
  String? _parentOf(int row) {
    final r = index.catalog.recordings[row];
    return _seen.of[r.id] ?? r.group?.id ?? _all.pageOf(row);
  }

  @override
  Future<Series> getSeries(String seriesId) async {
    final group = index.groupOf(seriesId);
    if (group == null) {
      throw ContentNotFoundException(kind: 'series', id: seriesId);
    }
    return _series(
      group,
      from:
          _seen.of[group.id] ??
          _all.pageOf(group.recordings.first.index, group: group),
    );
  }

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) async {
    final series = await getSeries(seriesId);
    return [
      for (final (i, id) in series.lectureRefs.indexed)
        _lecture(index.byId[id]!, from: series.id, order: i),
    ];
  }

  /// The classes on [page] and the pages under it, in order, with their
  /// seconds. The pages cross each other over and over, so that walking them
  /// would take in the same classes many times.
  List<({String id, int seconds})> classesUnder(UserTarget page) {
    final rows = switch (page) {
      NavigationTagUserTarget(:final id) => switch (_scope(id)) {
        final scope => _treeOf(scope).inOrder(scope),
      },
      SeriesUserTarget(:final id) => switch (index.groupOf(id)) {
        final group? => _rows(group),
        null => const <int>[],
      },
      LectureUserTarget(:final id) => [?index.rowOf(id)],
      MetaTagUserTarget() => const <int>[],
    };
    return [
      for (final r in rows.map((row) => index.catalog.recordings[row]))
        (id: r.id, seconds: (r.duration ?? Duration.zero).inSeconds),
    ];
  }

  @override
  Future<List<NavigationCrumb>> resolveTags(List<UserTarget> targets) async => [
    for (final target in targets)
      NavigationCrumb(
        target: switch (target) {
          NavigationTagUserTarget(:final id) => NavigationChild.subTag(
            await getNavigationTag(id),
          ),
          SeriesUserTarget(:final id) => NavigationChild.series(
            await getSeries(id),
          ),
          _ => throw ArgumentError('Not a tag or a series: $target'),
        },
      ),
  ];

  @override
  Future<MetaTag> getMetaTag(String id) async =>
      throw ContentNotFoundException(kind: 'metaTag', id: id);
}

/// Where each class and series was last listed. The archive lists a class in
/// many places (its speaker, its chapter, its day), and the core's tree has
/// one parent for each: the place the listener came to it from, which is what
/// the breadcrumbs should show and where autoplay should go on. One that was
/// opened without a list is under its series, or its speaker.
class PagesSeen {
  final of = <String, String>{};

  /// The tree with every language, kept when they change.
  ArchiveTree? _all;

  ArchiveTree _treeIn(CatalogIndex index, {required bool inHebrew}) {
    final kept = _all;
    if (kept != null && kept.inHebrew == inHebrew) return kept;
    return _all = ArchiveTree(index, inHebrew: inHebrew);
  }
}

extension NameIn on Bilingual {
  /// The name in the interface's language, else in the other.
  String of(AppLocalizations words) =>
      (words.isHebrew ? he ?? en : en ?? he) ?? '';
}
