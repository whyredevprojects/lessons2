import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:data_models/data_models.dart';

import 'archive_tree.dart';
import 'bidi.dart';
import 'catalog_index.dart';
import 'language_filter.dart';
import 'scope.dart';

/// The archive's pages as the core's content tree: a page is a
/// [NavigationTag], a series or a class in parts is a [Series].
///
/// The lists have only the classes in [languages]. What is opened by itself
/// (a favorite, a download, a link) is found whatever they are, and a page
/// with nothing in them shows what it has.
class ArchiveContent implements ContentDataSource {
  ArchiveContent(this.index, this.languages, this._seen)
    : _all = _seen.all ??= ArchiveTree(index),
      _tree = languages.isAll
          ? _seen.all!
          : ArchiveTree(index, where: languages.passes);

  final CatalogIndex index;
  final Set<SpokenLanguage> languages;
  final PagesSeen _seen;
  final ArchiveTree _all;
  final ArchiveTree _tree;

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
          FolderEntry(:final id, :final name, :final count) =>
            NavigationChild.subTag(
              NavigationTag(
                id: id,
                title: _title(name),
                description: joinIsolated([
                  classCount(count),
                  if (name.en != null) ?name.he,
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
    if (scope.page case final p?) return Bilingual('Page $p', null);
    if (scope.last == Scope.facetId(scope.facet ?? '')) {
      return ArchiveTree.facets[scope.facet]!;
    }
    return switch (scope.last) {
      Scope.speakersPart => const Bilingual('Speakers', null),
      Scope.fewClasses => const Bilingual('More speakers', null),
      Scope.teachers => const Bilingual('By speaker', null),
      Scope.series => const Bilingual('Series', null),
      Scope.rest => const Bilingual('Other classes', null),
      _ => index.speaker[scope.speaker]?.name ?? ArchiveTree.unknownSpeaker,
    };
  }

  static String _title(Bilingual name) => directed(name.text);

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
            title: 'This class at ${Uri.parse(url).host}',
            url: url,
          ),
      ],
      parentId: from,
      displayOrder: order,
    );
  }

  static String? _subtitle(Recording r) {
    final parts = [
      if (r.speaker case final s?) s.name.text,
      if (r.language case final l?) l.label,
    ];
    return parts.isEmpty ? null : joinIsolated(parts);
  }

  @override
  Future<Lecture> getLecture(String lectureId) async {
    final row = index.rowOf(lectureId);
    if (row == null) {
      throw ContentNotFoundException(kind: 'lecture', id: lectureId);
    }
    final r = index.catalog.recordings[row];
    return _lecture(
      row,
      from: _seen.of[r.id] ?? r.group?.id ?? _all.pageOf(row),
    );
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
  ArchiveTree? all;
}
