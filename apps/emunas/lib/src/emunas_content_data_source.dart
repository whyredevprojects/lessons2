import 'package:data_models/data_models.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:l10n/l10n.dart';

import 'class_labels.dart';
import 'emunas_audio.dart';

/// The bundled catalog as the core's content tree, its folders named in the
/// interface's language ([words]).
///
/// - The catalog has a tree for each language of the classes. Those of the
///   languages that aren't [hidden] are one tree here ([_merged]).
/// - A series, and a shiur recorded in parts, is a [Series]; every other
///   group is a [NavigationTag], and so are the series on the home page,
///   since a home tile opens a tag.
///
/// Favorites, recents, positions and downloads are saved by id, so the
/// catalog's ids are used as they are, and each opens whatever is hidden.
class EmunasContentDataSource implements ContentDataSource {
  EmunasContentDataSource(
    EmunasCatalog catalog, {
    required this.words,
    this.hidden = const {},
  }) : _labels = ClassLabels(catalog, words),
       reader = catalog.languages.firstWhere(
         (l) => l.code == words.localeName,
         orElse: () => catalog.languages.first,
       ) {
    final shown = [
      for (final a in catalog.areas)
        if (!hidden.contains(a.id)) a,
    ];
    _mixed = shown.length > 1;
    for (final (i, (:item, :area)) in _merged([
      for (final a in shown) (area: a.id, items: a.items),
    ]).indexed) {
      final tag = _addTag(item as EmunasGroup, null, i);
      final twin = _mixed && _mergeKey(item, area) != null && !_isFolder(item);
      final tile = _homeTile(tag, language: twin ? area : null);
      _home.add(tile);
      _homeTitles[tag.id] = tile.title;
    }
    for (final a in catalog.areas) {
      if (shown.contains(a)) continue;
      for (final (i, item) in a.items.indexed) {
        _addTag(item, null, i);
      }
    }
  }

  final AppLocalizations words;

  /// By code.
  final Set<String> hidden;

  final ClassLabels _labels;

  /// The language of the notes to show with the interface's.
  final ContentLanguage reader;

  /// Whether the lists have classes in several languages.
  late final bool _mixed;
  final _home = <TopLevelItem>[];
  final _homeTitles = <String, String>{};
  final _tags = <String, NavigationTag>{};
  final _series = <String, Series>{};
  final _lectures = <String, Lecture>{};
  final _children = <String, List<NavigationChild>>{};

  /// The folders that are part of another here, by id.
  final _mergedInto = <String, String>{};

  TopLevelItem _homeTile(NavigationTag tag, {required String? language}) =>
      TopLevelItem(
        id: 'top_${tag.id}',
        title: language == null
            ? tag.title
            : joinIsolated([tag.title, words.languageName(language)]),
        target: TopLevelTarget.navigationTag(tag.id),
      );

  // One tree of several languages'.

  static bool _isFolder(EmunasItem item) => switch (item) {
    EmunasGroup(kind: EmunasGroupKind.series || EmunasGroupKind.parts) ||
    EmunasClass() => false,
    EmunasGroup() => true,
  };

  /// What [item] is in every language: its id without the [area] that ids of
  /// the catalog begin or end with. Null for a class, and an id without one.
  static String? _mergeKey(EmunasItem item, String area) {
    final id = item.id;
    if (item is! EmunasGroup) return null;
    if (id.startsWith('$area-')) return id.substring(area.length + 1);
    if (id.endsWith('-$area')) {
      return id.substring(0, id.length - area.length - 1);
    }
    return null;
  }

  /// The lists of several areas as one, each area's order kept. A folder that
  /// both have (Purim) is one, under the first one's id; a series that both
  /// have (the Tanya) stays two, side by side, being different classes.
  List<({EmunasItem item, String area})> _merged(
    List<({String area, List<EmunasItem> items})> lists,
  ) {
    final groups =
        <({String? key, List<({EmunasItem item, String area})> of})>[];
    final classes = <({EmunasItem item, String area})>[];
    for (final (:area, :items) in lists) {
      var at = 0;
      for (final item in items) {
        if (item is EmunasClass) {
          classes.add((item: item, area: area));
          continue;
        }
        final key = _mergeKey(item, area);
        final same = key == null
            ? -1
            : groups.indexWhere(
                (g) =>
                    g.key == key &&
                    _isFolder(g.of.first.item) == _isFolder(item),
              );
        if (same < 0) {
          groups.insert(at++, (key: key, of: [(item: item, area: area)]));
        } else {
          groups[same].of.add((item: item, area: area));
          at = same + 1;
        }
      }
    }
    return [
      for (final (key: _, :of) in groups)
        if (of.length == 1 || !_isFolder(of.first.item))
          ...of
        else
          (item: _asOne(of), area: of.first.area),
      ...classes,
    ];
  }

  EmunasGroup _asOne(List<({EmunasItem item, String area})> folders) {
    final first = folders.first.item as EmunasGroup;
    for (final f in folders.skip(1)) {
      _mergedInto[f.item.id] = first.id;
    }
    return EmunasGroup(
      id: first.id,
      kind: first.kind,
      title: first.title,
      items: [
        for (final m in _merged([
          for (final f in folders)
            (area: f.area, items: (f.item as EmunasGroup).items),
        ]))
          m.item,
      ],
    );
  }

  // The tree.

  NavigationTag _addTag(EmunasGroup group, String? parentId, int order) {
    final tag = _tags[group.id] = NavigationTag(
      id: group.id,
      title: _text(group.title),
      parentId: parentId,
      displayOrder: order,
    );
    _children[group.id] = [
      for (final (i, item) in group.items.indexed)
        switch (item) {
          EmunasClass() => NavigationChild.lecture(
            _addLecture(item, group.id, i),
          ),
          EmunasGroup(kind: EmunasGroupKind.series || EmunasGroupKind.parts) =>
            NavigationChild.series(_addSeries(item, group.id, i)),
          EmunasGroup() => NavigationChild.subTag(_addTag(item, group.id, i)),
        },
    ];
    return tag;
  }

  Series _addSeries(EmunasGroup group, String parentId, int order) {
    final classes = group.classes.toList();
    for (final (i, c) in classes.indexed) {
      _addLecture(c, group.id, i);
    }
    return _series[group.id] = Series(
      id: group.id,
      title: group.kind == EmunasGroupKind.parts
          ? _labels.shiurTitle(classes.first)
          : _text(group.title),
      subtitle: group.kind == EmunasGroupKind.parts
          ? _labels.subtitle(classes.first, withLanguage: _mixed)
          : null,
      lectureRefs: [for (final c in classes) c.id],
      parentId: parentId,
      displayOrder: order,
    );
  }

  Lecture _addLecture(
    EmunasClass c,
    String parentId,
    int order,
  ) => _lectures[c.id] = Lecture(
    id: c.id,
    title: _labels.title(c),
    subtitle: _labels.subtitle(c, withLanguage: _mixed),
    durationSeconds: c.duration.inMicroseconds / Duration.microsecondsPerSecond,
    representations: [
      MediaRepresentation(id: '${c.id}_audio', url: c.audioUrl, type: 'audio'),
      if (c.improvedAudioUrl case final url?)
        MediaRepresentation(
          id: '${c.id}_$improvedAudioId',
          url: url,
          type: 'audio',
          version: improvedAudioId,
        ),
    ],
    parentId: parentId,
    displayOrder: order,
  );

  // For the search.

  /// The page that [group] is on, which it can share with the same folder of
  /// another language, as the lists name it, and how many classes it leads to.
  ({UserTarget target, String title, int count}) pageOf(EmunasGroup group) {
    final id = _mergedInto[group.id] ?? group.id;
    if (_tags[id] case final tag?) {
      return (
        target: UserTarget.navigationTag(id),
        title: _homeTitles[id] ?? tag.title,
        count: _countUnder(id),
      );
    }
    final series = _series[id]!;
    return (
      target: UserTarget.series(id),
      title: series.title,
      count: series.lectureRefs.length,
    );
  }

  int _countUnder(String tagId) => _children[tagId]!.fold(
    0,
    (sum, child) =>
        sum +
        switch (child) {
          SeriesChild(:final series) => series.lectureRefs.length,
          SubTagChild(:final tag) => _countUnder(tag.id),
          _ => 1,
        },
  );

  Lecture lectureOf(EmunasClass c) => _lectures[c.id]!;

  String _text(LocalizedText text) => directed(text.pick(reader).value);

  @override
  Future<HomeData> getHomeData() async => HomeData(topLevelItems: _home);

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) async =>
      switch (target) {
        NavigationTagUserTarget(:final id) =>
          _children[_mergedInto[id] ?? id] ?? const [],
        _ => throw ArgumentError('Only navigation tags have children: $target'),
      };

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
  Future<Lecture> getLecture(String lectureId) async =>
      _find(_lectures, 'lecture', lectureId);

  @override
  Future<Series> getSeries(String seriesId) async =>
      _find(_series, 'series', seriesId);

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) async => [
    for (final id in (await getSeries(seriesId)).lectureRefs) _lectures[id]!,
  ];

  @override
  Future<NavigationTag> getNavigationTag(String id) async =>
      _find(_tags, 'navigationTag', _mergedInto[id] ?? id);

  @override
  Future<MetaTag> getMetaTag(String id) async =>
      throw ContentNotFoundException(kind: 'metaTag', id: id);

  static T _find<T>(Map<String, T> items, String kind, String id) =>
      items[id] ?? (throw ContentNotFoundException(kind: kind, id: id));
}
