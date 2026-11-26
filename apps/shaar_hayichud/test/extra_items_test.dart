// The catalog's `extra` flag (sections: still published, but not offered by
// default) reaches the app's models on the marked node only, and app_core
// derives that everything under it is extra too.
import 'package:app_shell/app_shell.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud/shaar_hayichud.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import 'bundled_snapshot.dart';

void main() {
  final catalog = parseCatalog(readBundledSnapshot('catalog.json'));
  final content = ShaarHayichudContent.fromCatalog(catalog);
  final ds = ShaarHayichudContentDataSource(content);

  TopLevelItem tile(String id) =>
      content.topLevelItems.singleWhere((t) => t.id == 'top_$id');

  /// Every series and lecture whose `parentId` chain reaches the tag [root].
  Iterable<UserTarget> descendantsOf(String root) sync* {
    bool under(String? parentId) {
      for (var id = parentId; id != null;) {
        if (id == root) return true;
        id = content.navTags[id]?.parentId ?? content.series[id]?.parentId;
      }
      return false;
    }

    for (final tag in content.navTags.values) {
      if (under(tag.parentId)) yield UserTarget.navigationTag(tag.id);
    }
    for (final s in content.series.values) {
      if (under(s.parentId)) yield UserTarget.series(s.id);
    }
    for (final l in content.lectures.values) {
      if (under(l.parentId)) yield UserTarget.lecture(l.id);
    }
  }

  for (final id in ['75', '73']) {
    group('series $id', () {
      test('is extra: both its home tile and its nav tag', () {
        expect(tile(id).extra, isTrue);
        expect(content.navTags[id]!.extra, isTrue);
      });

      test('marks only itself; its descendants carry no flag of their own', () {
        final descendants = descendantsOf(id).toList();
        expect(descendants, isNotEmpty);
        for (final t in descendants) {
          final extra = switch (t) {
            NavigationTagUserTarget(:final id) => content.navTags[id]!.extra,
            SeriesUserTarget(:final id) => content.series[id]!.extra,
            LectureUserTarget(:final id) => content.lectures[id]!.extra,
            MetaTagUserTarget() => fail('unexpected target $t'),
          };
          expect(extra, isFalse, reason: '$t');
        }
      });

      test('its descendants are effectively extra', () async {
        expect(
          await isTargetEffectivelyExtra(ds, UserTarget.navigationTag(id)),
          isTrue,
        );
        for (final t in descendantsOf(id)) {
          expect(await isTargetEffectivelyExtra(ds, t), isTrue, reason: '$t');
        }
      });
    });
  }

  for (final id in ['90', '102']) {
    test('the edited series $id is not extra, nor anything under it', () async {
      expect(tile(id).extra, isFalse);
      expect(content.navTags[id]!.extra, isFalse);
      expect(
        await isTargetEffectivelyExtra(ds, UserTarget.navigationTag(id)),
        isFalse,
      );
      final descendants = descendantsOf(id).toList();
      expect(descendants, isNotEmpty);
      for (final t in descendants) {
        expect(await isTargetEffectivelyExtra(ds, t), isFalse, reason: '$t');
      }
    });
  }

  test(
    'the mapping agrees with the catalog on what is effectively extra',
    () async {
      final expected = catalog.effectivelyExtraIds();
      for (final l in content.lectures.values) {
        expect(
          await isTargetEffectivelyExtra(ds, UserTarget.lecture(l.id)),
          expected.contains(l.id),
          reason: l.id,
        );
      }
    },
  );
}
