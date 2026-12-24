import 'package:data_models/data_models.dart';
import 'package:emunas_data/emunas_data.dart';

import 'bidi.dart';
import 'class_labels.dart';
import 'emunas_audio.dart';

/// The bundled catalog as the core's content tree.
///
/// - An area of the catalog is a [ContentArea], named in its own language.
/// - A series, and a shiur recorded in parts, is a [Series]; every other
///   group is a [NavigationTag], and so are the series on an area's home
///   page, since a home tile opens a tag.
///
/// Favorites, recents, positions and downloads are saved by id, so the
/// catalog's ids are used as they are.
class EmunasContentDataSource implements ContentDataSource {
  EmunasContentDataSource(EmunasCatalog catalog)
    : _labels = ClassLabels(catalog) {
    for (final area in catalog.areas) {
      final reader = catalog.language(area.id);
      _areas.add(
        ContentArea(
          id: area.id,
          title: _text(area.title, reader),
          topLevelItems: [
            for (final (i, group) in area.items.indexed)
              _homeTile(_addTag(group, null, i, reader)),
          ],
        ),
      );
    }
  }

  final ClassLabels _labels;
  final _areas = <ContentArea>[];
  final _tags = <String, NavigationTag>{};
  final _series = <String, Series>{};
  final _lectures = <String, Lecture>{};
  final _children = <String, List<NavigationChild>>{};

  static TopLevelItem _homeTile(NavigationTag tag) => TopLevelItem(
    id: 'top_${tag.id}',
    title: tag.title,
    target: TopLevelTarget.navigationTag(tag.id),
  );

  NavigationTag _addTag(
    EmunasGroup group,
    String? parentId,
    int order,
    ContentLanguage reader,
  ) {
    final tag = _tags[group.id] = NavigationTag(
      id: group.id,
      title: _text(group.title, reader),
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
            NavigationChild.series(_addSeries(item, group.id, i, reader)),
          EmunasGroup() => NavigationChild.subTag(
            _addTag(item, group.id, i, reader),
          ),
        },
    ];
    return tag;
  }

  Series _addSeries(
    EmunasGroup group,
    String parentId,
    int order,
    ContentLanguage reader,
  ) {
    final classes = group.classes.toList();
    for (final (i, c) in classes.indexed) {
      _addLecture(c, group.id, i);
    }
    return _series[group.id] = Series(
      id: group.id,
      title: group.kind == EmunasGroupKind.parts
          ? _labels.shiurTitle(classes.first)
          : _text(group.title, reader),
      subtitle: group.kind == EmunasGroupKind.parts
          ? _labels.subtitle(classes.first)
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
    subtitle: _labels.subtitle(c),
    durationSeconds: c.duration.inMicroseconds / Duration.microsecondsPerSecond,
    representations: [
      MediaRepresentation(id: '${c.id}_audio', url: c.audioUrl, type: 'audio'),
      if (c.improvedAudioUrl case final url?)
        MediaRepresentation(
          id: '${c.id}_${improvedAudio.id}',
          url: url,
          type: 'audio',
          version: improvedAudio.id,
        ),
    ],
    parentId: parentId,
    displayOrder: order,
  );

  static String _text(LocalizedText text, ContentLanguage reader) {
    final value = text.pick(reader).value;
    return reader.isRtl && startsInHebrew(value) ? rtl(value) : value;
  }

  @override
  Future<HomeData> getHomeData() async => HomeData(areas: _areas);

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) async =>
      switch (target) {
        NavigationTagUserTarget(:final id) => _children[id] ?? const [],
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
      _find(_tags, 'navigationTag', id);

  @override
  Future<MetaTag> getMetaTag(String id) async =>
      throw ContentNotFoundException(kind: 'metaTag', id: id);

  static T _find<T>(Map<String, T> items, String kind, String id) =>
      items[id] ?? (throw ContentNotFoundException(kind: kind, id: id));
}
