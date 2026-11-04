import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('lectureIdsUnderTag (via progressIndex)', () {
    test(
      'walks navigation tree: lectures + series, dedup across paths',
      () async {
        final ds = _FixtureContentDataSource(
          moduleTagIds: const ['tagA'],
          navChildren: {
            'tagA': [
              NavigationChild.lecture(_lec('lecDirect')),
              NavigationChild.series(
                const Series(
                  id: 's1',
                  title: 'S1',
                  lectureRefs: ['lecS1a', 'lecS1b'],
                ),
              ),
              NavigationChild.subTag(
                const NavigationTag(id: 'tagSub', title: 'Sub'),
              ),
            ],
            'tagSub': [
              NavigationChild.lecture(_lec('lecSub')),
              // Same lecture also reachable via the parent tag — should dedup.
              NavigationChild.lecture(_lec('lecDirect')),
            ],
          },
          seriesLectures: {
            's1': [_lec('lecS1a'), _lec('lecS1b')],
          },
        );

        final container = ProviderContainer(
          overrides: [contentDataSourceProvider.overrideWithValue(ds)],
        );
        addTearDown(container.dispose);

        final ids = await container.read(
          lectureIdsUnderTagProvider('tagA').future,
        );

        expect(ids.toSet(), {'lecDirect', 'lecS1a', 'lecS1b', 'lecSub'});
      },
    );

    test('MetaTagChild lectures are excluded from denominators '
        '(meta tags are cross-cutting filters, not progress homes)', () async {
      // Product rule: a lecture only counts toward a tag's progress if it
      // is reachable via the navigation tree (sub-tags / series / direct
      // children). MetaTagChild is intentionally skipped — see
      // packages/app_core/CLAUDE.md → "Progress denominators".
      final ds = _FixtureContentDataSource(
        moduleTagIds: const ['tagA'],
        navChildren: {
          'tagA': [
            NavigationChild.lecture(_lec('lecNav')),
            const NavigationChild.metaTag(
              MetaTag(id: 'metaSpeaker', title: 'Speaker', category: 'speaker'),
            ),
          ],
        },
        seriesLectures: const {},
      );

      final container = ProviderContainer(
        overrides: [contentDataSourceProvider.overrideWithValue(ds)],
      );
      addTearDown(container.dispose);

      final ids = await container.read(
        lectureIdsUnderTagProvider('tagA').future,
      );

      expect(ids, ['lecNav']);
      expect(
        ds.metaTagChildLookups,
        isEmpty,
        reason: 'meta tags should not be expanded',
      );
    });
  });

  group('progressIndex', () {
    test('data source is not queried again after index warmup', () async {
      // Two modules: tagA (started) and tagB (not started).
      // After the index is warmed up, reading tagProgress(tagA) must not
      // trigger any additional getChildren calls.
      final ds = _FixtureContentDataSource(
        moduleTagIds: const ['tagA', 'tagB'],
        navChildren: {
          'tagA': [NavigationChild.lecture(_lec('lecA'))],
          'tagB': [NavigationChild.lecture(_lec('lecB'))],
        },
        seriesLectures: const {},
      );

      final fakeUserState = FakeUserStateDataSource(completions: const []);

      final container = ProviderContainer(
        overrides: [
          contentDataSourceProvider.overrideWithValue(ds),
          userStateDataSourceProvider.overrideWithValue(fakeUserState),
        ],
      );
      addTearDown(container.dispose);

      // Warm up the index.
      await container.read(progressIndexProvider.future);
      final callsAfterWarmup = ds.getChildrenCallCount;

      // Reading tagProgress should not call getChildren again.
      await container.read(tagProgressProvider('tagA').future);
      expect(
        ds.getChildrenCallCount,
        equals(callsAfterWarmup),
        reason: 'tagProgress reads from the index, not the data source',
      );
    });

    test('startedModuleIds returns only modules with completions', () async {
      final ds = _FixtureContentDataSource(
        moduleTagIds: const ['tagA', 'tagB'],
        navChildren: {
          'tagA': [NavigationChild.lecture(_lec('lecA'))],
          'tagB': [NavigationChild.lecture(_lec('lecB'))],
        },
        seriesLectures: const {},
      );

      final fakeUserState = FakeUserStateDataSource(
        completions: [
          CompletionItem(lectureId: 'lecA', completedAt: DateTime(2024)),
        ],
      );

      final container = ProviderContainer(
        overrides: [
          contentDataSourceProvider.overrideWithValue(ds),
          userStateDataSourceProvider.overrideWithValue(fakeUserState),
        ],
      );
      addTearDown(container.dispose);

      final started = await container.read(startedModuleIdsProvider.future);
      expect(started, {'tagA'});
      expect(started, isNot(contains('tagB')));
    });
  });
}

Lecture _lec(String id) => Lecture(id: id, title: id, durationSeconds: 0);

class _FixtureContentDataSource implements ContentDataSource {
  _FixtureContentDataSource({
    required List<String> moduleTagIds,
    required Map<String, List<NavigationChild>> navChildren,
    required Map<String, List<Lecture>> seriesLectures,
  }) : _moduleTagIds = moduleTagIds,
       _navChildren = navChildren,
       _seriesLectures = seriesLectures;

  final List<String> _moduleTagIds;
  final Map<String, List<NavigationChild>> _navChildren;
  final Map<String, List<Lecture>> _seriesLectures;
  final List<String> metaTagChildLookups = [];
  int getChildrenCallCount = 0;

  @override
  Future<HomeData> getHomeData() async => HomeData(
    topLevelItems:
        _moduleTagIds
            .map(
              (id) => TopLevelItem(
                id: id,
                title: id,
                target: TopLevelTarget.navigationTag(id),
              ),
            )
            .toList(),
  );

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) async {
    getChildrenCallCount++;
    return switch (target) {
      NavigationTagUserTarget(:final id) => _navChildren[id] ?? const [],
      MetaTagUserTarget(:final id) => () {
        metaTagChildLookups.add(id);
        return const <NavigationChild>[];
      }(),
      _ => const [],
    };
  }

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) async =>
      _seriesLectures[seriesId] ?? const [];

  @override
  Future<Lecture> getLecture(String lectureId) => throw UnimplementedError();

  @override
  Future<MetaTag> getMetaTag(String id) => throw UnimplementedError();

  @override
  Future<NavigationTag> getNavigationTag(String id) async =>
      NavigationTag(id: id, title: id);

  @override
  Future<Series> getSeries(String seriesId) => throw UnimplementedError();

  @override
  Future<List<NavigationCrumb>> resolveTags(List<UserTarget> targets) async =>
      const [];
}
