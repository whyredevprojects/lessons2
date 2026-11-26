import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/extra_tree_fixture.dart';

void main() {
  late ExtraTreeFixture ds;
  setUp(() => ds = ExtraTreeFixture());

  group('isTargetEffectivelyExtra', () {
    test('an item marked extra, and everything under it', () async {
      expect(
        await isTargetEffectivelyExtra(ds, UserTarget.navigationTag('X')),
        isTrue,
      );
      expect(
        await isTargetEffectivelyExtra(ds, UserTarget.series('XS')),
        isTrue,
      );
      expect(
        await isTargetEffectivelyExtra(ds, UserTarget.lecture('xs1')),
        isTrue,
      );
      expect(
        await isTargetEffectivelyExtra(ds, UserTarget.lecture('s2')),
        isTrue,
      );
      expect(
        await isTargetEffectivelyExtra(ds, UserTarget.lecture('y1')),
        isTrue,
      );
      expect(
        await isTargetEffectivelyExtra(ds, UserTarget.lecture('e1')),
        isTrue,
      );
    });

    test('not its parents or siblings', () async {
      expect(
        await isTargetEffectivelyExtra(ds, UserTarget.navigationTag('A')),
        isFalse,
      );
      expect(
        await isTargetEffectivelyExtra(ds, UserTarget.series('S')),
        isFalse,
      );
      expect(
        await isTargetEffectivelyExtra(ds, UserTarget.lecture('s1')),
        isFalse,
      );
      expect(
        await isTargetEffectivelyExtra(ds, UserTarget.lecture('a1')),
        isFalse,
      );
    });

    test('an unknown item is not extra', () async {
      expect(
        await isTargetEffectivelyExtra(ds, UserTarget.lecture('nope')),
        isFalse,
      );
    });
  });

  test('extraRootOf is the nearest marked item, or null', () async {
    expect(
      await extraRootOf(ds, UserTarget.lecture('xs1')),
      UserTarget.navigationTag('X'),
    );
    expect(
      await extraRootOf(ds, UserTarget.lecture('s2')),
      UserTarget.lecture('s2'),
    );
    expect(await extraRootOf(ds, UserTarget.lecture('s1')), isNull);
  });

  group('extraChildContaining', () {
    Future<String?> of(
      UserTarget? list,
      String lectureId, {
      String? seriesId,
    }) => extraChildContaining(
      ds,
      list,
      ds.lecture(lectureId),
      seriesId: seriesId,
    );

    test('the extra child of a tag that holds the class', () async {
      expect(
        await of(UserTarget.navigationTag('A'), 'xs1', seriesId: 'XS'),
        UserTarget.navigationTag('X').key,
      );
      expect(
        await of(UserTarget.navigationTag('A'), 'y1', seriesId: 'Y'),
        UserTarget.series('Y').key,
      );
      expect(
        await of(UserTarget.navigationTag('A'), 's1', seriesId: 'S'),
        isNull,
      );
    });

    test(
      'inside extra content nothing is extra relative to the page',
      () async {
        expect(
          await of(UserTarget.navigationTag('X'), 'xs1', seriesId: 'XS'),
          isNull,
        );
      },
    );

    test('an extra lecture of a series', () async {
      expect(
        await of(UserTarget.series('S'), 's2'),
        UserTarget.lecture('s2').key,
      );
      expect(await of(UserTarget.series('S'), 's3'), isNull);
    });

    test('the home list: an extra top-level item', () async {
      expect(await of(null, 'e1'), UserTarget.navigationTag('E').key);
      expect(await of(null, 'xs1'), isNull);
    });

    test('the home list: a tile marked extra whose tag is not', () async {
      ds.topLevelItems = const [
        TopLevelItem(
          id: 'R',
          title: 'R',
          target: TopLevelTarget.navigationTag('R'),
          extra: true,
        ),
      ];
      expect(await of(null, 'a1'), UserTarget.navigationTag('R').key);
    });

    test('a list the class is not under', () async {
      expect(await of(UserTarget.navigationTag('B'), 'xs1'), isNull);
    });
  });

  group('providers', () {
    test('isEffectivelyExtraProvider', () async {
      final container = ProviderContainer(
        overrides: [contentDataSourceProvider.overrideWithValue(ds)],
      );
      addTearDown(container.dispose);
      expect(
        await container.read(
          isEffectivelyExtraProvider(UserTarget.lecture('x1')).future,
        ),
        isTrue,
      );
      expect(
        await container.read(
          isEffectivelyExtraProvider(UserTarget.lecture('a1')).future,
        ),
        isFalse,
      );
    });

    test('playingInsideExtraOfProvider follows the loaded class', () async {
      final container = ProviderContainer(
        overrides: [
          contentDataSourceProvider.overrideWithValue(ds),
          playbackProvider.overrideWith(
            () => _FixedPlayback(
              PlaybackState(currentLecture: ds.lecture('xs1'), seriesId: 'XS'),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      expect(
        await container.read(
          playingInsideExtraOfProvider(UserTarget.navigationTag('A')).future,
        ),
        UserTarget.navigationTag('X').key,
      );
      expect(
        await container.read(playingInsideExtraOfProvider(null).future),
        isNull,
      );
    });

    test('playingInsideExtraOfProvider is null with nothing loaded', () async {
      final container = ProviderContainer(
        overrides: [
          contentDataSourceProvider.overrideWithValue(ds),
          playbackProvider.overrideWith(
            () => _FixedPlayback(const PlaybackState()),
          ),
        ],
      );
      addTearDown(container.dispose);
      expect(
        await container.read(
          playingInsideExtraOfProvider(UserTarget.navigationTag('A')).future,
        ),
        isNull,
      );
    });
  });
}

class _FixedPlayback extends PlaybackNotifier {
  _FixedPlayback(this._state);
  final PlaybackState _state;

  @override
  PlaybackState build() => _state;
}
