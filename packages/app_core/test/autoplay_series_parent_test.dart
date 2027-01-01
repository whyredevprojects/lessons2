import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/playback_harness.dart';

/// A class whose parent is [parentId]: a series, or a navigation tag.
Lecture inParent(String id, String parentId) =>
    lec(id).copyWith(parentId: parentId);

Series seriesOf(String id, List<String> lectureRefs, {String? parentId}) =>
    Series(id: id, title: id, lectureRefs: lectureRefs, parentId: parentId);

void main() {
  // s1 = a, b, c. The classes name s1 as their parent, the way the archive
  // and emunas data sources do, and no series id is passed when they play.
  final a = inParent('a', 's1');
  final b = inParent('b', 's1');
  final c = inParent('c', 's1');
  final catalog = StubCatalog(
    {'a': a, 'b': b, 'c': c},
    {
      's1': seriesOf('s1', ['a', 'b', 'c']),
    },
  );

  group(
    'NextLectureFinder with a series as the parent and no series given',
    () {
      test('mid-series, goes on to the next class in the series', () async {
        final found = await NextLectureFinder(catalog).findNext(a);
        expect(found?.$1.id, 'b');
        expect(found?.$2, 's1');
      });

      test(
        'the last class of the series stops where the series ends',
        () async {
          // The series has no parent here, so nothing follows it.
          expect(await NextLectureFinder(catalog).findNext(c), isNull);
        },
      );

      test(
        'a lookup failure other than not-found is not a normal end',
        () async {
          final finder = NextLectureFinder(_BrokenSeriesCatalog());
          expect(finder.findNext(a), throwsA(isA<StateError>()));
        },
      );
    },
  );

  group('PlaybackNotifier with a class loaded without its series', () {
    test(
      'completes, and the next class of the series loads and plays',
      () async {
        final h = PlaybackHarness(catalog: catalog, realNextLecture: true);
        addTearDown(h.dispose);
        await h.load(a);
        h.player.emitProcessingState(AudioProcessingState.completed);
        await pumpEventQueue();

        expect(h.state.currentLecture?.id, 'b');
        expect(h.state.seriesId, 's1');
        expect(h.player.setSourceCalls.map((u) => u.path), [
          '/a.mp3',
          '/b.mp3',
        ]);
        expect(h.state.isPlaying, isTrue);
      },
    );

    test('the series is followed to its end and stops there', () async {
      final h = PlaybackHarness(catalog: catalog, realNextLecture: true);
      addTearDown(h.dispose);
      await h.load(c);
      h.player.emitProcessingState(AudioProcessingState.completed);
      await pumpEventQueue();

      expect(h.state.currentLecture?.id, 'c');
      expect(h.state.isPlaying, isFalse);
      expect(h.player.setSourceCalls, hasLength(1));
    });
  });
}

class _BrokenSeriesCatalog extends StubCatalog {
  _BrokenSeriesCatalog() : super({'a': inParent('a', 's1')});

  @override
  Future<Series> getSeries(String seriesId) async =>
      throw StateError('store is down');
}
