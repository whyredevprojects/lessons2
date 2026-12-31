import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';

/// Series 0 is teacher W's; 7 is teacher M's (9, not on the chapter, is W's
/// too in the tests that say so).
const _teachers = {'0': 'W', '7': 'M'};

ChapterAlignmentsLecture _l(String id, String series, {double? from}) =>
    ChapterAlignmentsLecture(
      id: id,
      url: 'u/$id',
      title: 'Part $id',
      seriesId: series,
      series: 'Teacher $series',
      teacher: _teachers[series],
      part: '',
      durationSeconds: 600,
      alignment: '',
      chapterStartSeconds: from,
    );

ChapterAlignmentsRef _r(int lecture, double start, double end) =>
    ChapterAlignmentsRef(
      lecture: lecture,
      startSeconds: start,
      endSeconds: end,
      confidence: 1,
    );

/// Teacher 0 has A; teacher 7 has B and D.
/// U, of a series of its own, reads no line.
/// l1: A only. l2: A and D. l3: B only. l4: nothing.
final _data = ChapterAlignments(
  chapter: 'chapter_01',
  lectures: [_l('A', '0'), _l('B', '7'), _l('D', '7'), _l('U', '8', from: 60)],
  lines: [
    ChapterAlignmentsLine(lineId: 'l1', refs: [_r(0, 10, 20)]),
    ChapterAlignmentsLine(lineId: 'l2', refs: [_r(0, 20, 30), _r(2, 40, 50)]),
    ChapterAlignmentsLine(lineId: 'l3', refs: [_r(1, 5, 9)]),
    const ChapterAlignmentsLine(lineId: 'l4', refs: []),
  ],
);

/// The next chapter: A goes on into it at 300, after its place in [_data].
final _next = ChapterAlignments(
  chapter: 'chapter_02',
  lectures: [_l('A', '0', from: 300), _l('U', '8', from: 200)],
  lines: [
    ChapterAlignmentsLine(lineId: 'm1', refs: [_r(0, 300, 310)]),
    ChapterAlignmentsLine(lineId: 'm2', refs: [_r(0, 400, 410)]),
  ],
);

class _Source implements TextSource {
  @override
  Future<List<String>> chapterKeys() async => ['chapter_01', 'chapter_02'];

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async =>
      key == 'chapter_02' ? _next : _data;

  @override
  Future<Chapter> chapter(String key) async => const [];
}

class _Content implements ContentDataSource {
  _Content({this.missing = const {}});

  final Set<String> missing;

  /// Lookups held until completed (a slow catalog).
  final gates = <String, Completer<void>>{};

  @override
  Future<Lecture> getLecture(String id) async {
    await gates[id]?.future;
    if (missing.contains(id)) throw StateError('no $id');
    return Lecture(
      id: id,
      title: id,
      durationSeconds: 600,
      representations: [
        MediaRepresentation(id: '${id}_r', url: 'u/$id', type: 'audio/mpeg'),
      ],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Playback extends PlaybackNotifier {
  final loads = <String>[];
  Duration? startedAt;

  @override
  PlaybackState build() => const PlaybackState();

  @override
  Future<void> load(
    Lecture lecture, {
    String? seriesId,
    Duration? startAt,
    bool startPlaying = true,
    bool inQueue = false,
  }) async {
    loads.add(lecture.id);
    startedAt = startAt;
    state = state.copyWith(
      currentLecture: lecture,
      isPlaying: startPlaying,
      position: startAt ?? Duration.zero,
    );
  }

  @override
  Future<void> seek(Duration position) async =>
      state = state.copyWith(position: position);

  @override
  Future<void> playFrom(Duration position) async =>
      state = state.copyWith(position: position, isPlaying: true);

  void set(PlaybackState s) => state = s;
}

Future<(ProviderContainer, _Playback)> _container({
  String? teacher,
  String? savedTeacher,
  Set<String> missing = const {},
  _Content? content,
  bool follows = false,
  FakeUserStateDataSource? user,
}) async {
  final playback = _Playback();
  final c = ProviderContainer(
    overrides: [
      ...textShellOverrides(source: _Source(), title: (_) => 'T'),
      contentDataSourceProvider.overrideWithValue(
        content ?? _Content(missing: missing),
      ),
      playbackProvider.overrideWith(() => playback),
      userStateDataSourceProvider.overrideWithValue(
        user ?? FakeUserStateDataSource(),
      ),
      if (follows) seriesFollowsClassProvider.overrideWithValue(true),
    ],
  );
  addTearDown(c.dispose);
  if (teacher != null) {
    await c
        .read(textSettingsProvider.notifier)
        .setPreferredSeries(teacher, teacher: savedTeacher);
  }
  return (c, playback);
}

Future<bool> _load(ProviderContainer c, String id) =>
    c.read(textPlaybackProvider).selectClass('chapter_01', id);

void main() {
  group('pure rules', () {
    test('teacherInEffect: the chosen class\'s teacher wins', () {
      expect(teacherInEffect(_data, 1, '0'), '7');
      expect(teacherInEffect(_data, null, '0'), '0');
      expect(teacherInEffect(_data, null, null), isNull);
    });

    test('linesWithoutTeacher: lines no class of theirs reads; empty lines '
        'and no teacher mark nothing', () {
      expect(linesWithoutTeacher(_data, '0'), {'l3'});
      expect(linesWithoutTeacher(_data, '7'), {'l1'});
      expect(linesWithoutTeacher(_data, null), isEmpty);
    });

    test('chosenClassIn: the loaded class when it reads the chapter', () {
      expect(chosenClassIn(_data, 'B'), 1);
      expect(chosenClassIn(_data, 'Z'), isNull);
      expect(chosenClassIn(_data, null), isNull);
    });

    test('classOnTeacherPick: the teacher\'s first class, only when another '
        'teacher\'s class is chosen', () {
      expect(classOnTeacherPick(_data, 0, '7')?.id, 'B');
      expect(classOnTeacherPick(_data, 1, '7'), isNull);
      expect(classOnTeacherPick(_data, null, '7'), isNull);
      expect(classOnTeacherPick(_data, 0, '9'), isNull);
    });

    test('classLineAt: the line at the time, else the last reached, else the '
        'first', () {
      // D reads l2 at 40-50 only; A reads l1 at 10-20 and l2 at 20-30.
      expect(classLineAt(_data, 0, const Duration(seconds: 5)), 'l1');
      expect(classLineAt(_data, 0, const Duration(seconds: 15)), 'l1');
      expect(classLineAt(_data, 0, const Duration(seconds: 25)), 'l2');
      expect(classLineAt(_data, 0, const Duration(seconds: 500)), 'l2');
      final none = ChapterAlignments(
        chapter: 'chapter_01',
        lectures: [_l('A', '0')],
        lines: const [],
      );
      expect(classLineAt(none, 0, Duration.zero), isNull);
    });
  });

  group('playLine', () {
    test('a line the chosen class doesn\'t read plays another class of its '
        'teacher, without a note, before the picked teacher', () async {
      final (c, playback) = await _container(teacher: '0');
      await _load(c, 'B');
      final result = await c
          .read(textPlaybackProvider)
          .playLine('chapter_01', _data, 'l2');
      expect(result?.lectureId, 'D');
      expect(result?.note, LinePlayNote.none);
      expect(playback.loads, ['B', 'D']);
    });

    test('a line no class of the teacher reads plays another teacher, '
        'noted', () async {
      final (c, _) = await _container(teacher: '0');
      await _load(c, 'B');
      final result = await c
          .read(textPlaybackProvider)
          .playLine('chapter_01', _data, 'l1');
      expect(result?.lectureId, 'A');
      expect(result?.note, LinePlayNote.otherTeacher);
    });

    test('no class chosen and the saved teacher not on the chapter: the '
        'default teacher plays, noted as such', () async {
      final (c, _) = await _container(teacher: '9');
      final result = await c
          .read(textPlaybackProvider)
          .playLine('chapter_01', _data, 'l1');
      expect(result?.lectureId, 'A');
      expect(result?.note, LinePlayNote.teacherNotOnChapter);
    });

    test('the saved series not on the chapter but another series of its '
        'teacher is: that one plays, with no note', () async {
      final (c, _) = await _container(teacher: '9', savedTeacher: 'M');
      expect(c.read(readerTeacherProvider('chapter_01')), isNull);
      await c.read(chapterFollowIndexProvider('chapter_01').future);
      expect(c.read(readerTeacherProvider('chapter_01'))?.id, '7');
      final result = await c
          .read(textPlaybackProvider)
          .playLine('chapter_01', _data, 'l3');
      expect(result?.lectureId, 'B');
      expect(result?.note, LinePlayNote.none);
    });

    test('the series shown is the one picked, or the chosen class\'s in an app '
        'that asks for it', () async {
      for (final follows in [false, true]) {
        final (c, _) = await _container(teacher: '0', follows: follows);
        await c.read(chapterFollowIndexProvider('chapter_01').future);
        expect(c.read(readerTeacherProvider('chapter_01'))?.id, '0');
        await _load(c, 'B');
        final choice = c.read(readerClassChoiceProvider('chapter_01'));
        expect(choice.teacher?.id, follows ? '7' : '0');
        expect(choice.chosen?.id, 'B');
      }
    });

    test('learnTeacher fills in the teacher of a series saved without one, '
        'from a chapter that has it', () async {
      final (c, _) = await _container(teacher: '7');
      final settings = c.read(textSettingsProvider.notifier);
      expect(c.read(textSettingsProvider).preferredTeacher, isNull);
      await settings.learnTeacher(_data.series);
      expect(c.read(textSettingsProvider).preferredTeacher, 'M');
      await settings.setPreferredSeries(null);
      expect(c.read(textSettingsProvider).preferredTeacher, isNull);
    });

    test('a class chosen: the saved teacher missing from the chapter is no '
        'note (the chosen class\'s teacher is in effect)', () async {
      final (c, _) = await _container(teacher: '9');
      await _load(c, 'B');
      final result = await c
          .read(textPlaybackProvider)
          .playLine('chapter_01', _data, 'l3');
      expect(result?.lectureId, 'B');
      expect(result?.note, LinePlayNote.none);
    });

    test(
      'a line no class reads, or a class not in the catalog: null',
      () async {
        final (c, _) = await _container(missing: {'A'});
        final playback = c.read(textPlaybackProvider);
        expect(await playback.playLine('chapter_01', _data, 'l4'), isNull);
        expect(await playback.playLine('chapter_01', _data, 'l1'), isNull);
      },
    );
  });

  group('selectClass', () {
    test(
      'keeps a class already loaded; reloads one whose load failed',
      () async {
        final (c, playback) = await _container();
        await _load(c, 'A');
        await _load(c, 'A');
        expect(playback.loads, ['A']);
        playback.set(c.read(playbackProvider).copyWith(error: 'failed'));
        await _load(c, 'A');
        expect(playback.loads, ['A', 'A']);
      },
    );

    test('plays on when something played, else stays paused', () async {
      final (c, playback) = await _container();
      await _load(c, 'A');
      expect(c.read(playbackProvider).isPlaying, isFalse);
      playback.set(c.read(playbackProvider).copyWith(isPlaying: true));
      await _load(c, 'B');
      expect(c.read(playbackProvider).isPlaying, isTrue);
    });

    test('a class loaded while it was looked up stands', () async {
      final content = _Content()..gates['B'] = Completer<void>();
      final (c, playback) = await _container(content: content);
      final choosing = _load(c, 'B');
      // A line tapped meanwhile loads A first.
      await c.read(textPlaybackProvider).playLine('chapter_01', _data, 'l1');
      content.gates['B']!.complete();
      expect(await choosing, isTrue);
      expect(c.read(playbackProvider).currentLecture?.id, 'A');
      expect(playback.loads, ['A']);
    });

    test('a line of the loaded class tapped while a class is looked up '
        'stands (it only seeks)', () async {
      final content = _Content()..gates['B'] = Completer<void>();
      final (c, playback) = await _container(content: content);
      await _load(c, 'A');
      final choosing = _load(c, 'B');
      await c.read(textPlaybackProvider).playLine('chapter_01', _data, 'l2');
      content.gates['B']!.complete();
      expect(await choosing, isTrue);
      expect(c.read(playbackProvider).currentLecture?.id, 'A');
      expect(playback.loads, ['A']);
    });

    group('a class that goes on into the next chapter', () {
      const minutes = Duration(minutes: 5);

      Future<PlaybackState> chosen(
        String chapter, {
        Duration saved = Duration.zero,
      }) async {
        final (c, _) = await _container(
          user: FakeUserStateDataSource()..savePosition('A', saved),
        );
        await c.read(textPlaybackProvider).selectClass(chapter, 'A');
        final offer = c.read(fromStartOfferProvider);
        final state = c.read(playbackProvider);
        expect(offer?.start, state.position == minutes ? Duration.zero : null);
        return state;
      }

      test('starts there at its part, and offers its start', () async {
        expect((await chosen('chapter_02')).position, minutes);
      });

      test('starts at its beginning in the chapter it opens on', () async {
        final state = await chosen(
          'chapter_01',
          saved: const Duration(seconds: 405),
        );
        expect(state.position, Duration.zero);
      });

      test('is moved there when it is loaded in the other chapter', () async {
        final (c, playback) = await _container();
        await _load(c, 'A');
        await c.read(textPlaybackProvider).selectClass('chapter_02', 'A');
        expect(playback.loads, ['A']);
        expect(c.read(playbackProvider).position, minutes);
        expect(c.read(playbackProvider).isPlaying, isFalse);
        // Chosen again further on in the chapter, it stays.
        await playback.seek(const Duration(seconds: 390));
        await c.read(textPlaybackProvider).selectClass('chapter_02', 'A');
        expect(c.read(playbackProvider).position, const Duration(seconds: 390));
      });

      test('resumes where it was saved in this chapter', () async {
        final (c, playback) = await _container(
          user: FakeUserStateDataSource()
            ..savePosition('A', const Duration(seconds: 390)),
        );
        await c.read(textPlaybackProvider).selectClass('chapter_02', 'A');
        // No start of its own: the player goes to the saved place.
        expect(playback.startedAt, isNull);
      });
    });

    test(
      'a class that reads no line starts at its place on each chapter',
      () async {
        for (final (chapter, saved, start) in [
          ('chapter_01', 0, 60),
          ('chapter_02', 0, 200),
          ('chapter_01', 250, 60),
          ('chapter_02', 100, 200),
          // Saved on the chapter itself: the player goes there.
          ('chapter_01', 100, null),
          ('chapter_02', 250, null),
        ]) {
          final (c, playback) = await _container(
            user: FakeUserStateDataSource()
              ..savePosition('U', Duration(seconds: saved)),
          );
          await c.read(textPlaybackProvider).selectClass(chapter, 'U');
          expect(
            playback.startedAt?.inSeconds,
            start,
            reason: '$chapter from $saved',
          );
        }
      },
    );

    test('a class not in the catalog: false, nothing loaded', () async {
      final (c, playback) = await _container(missing: {'B'});
      expect(
        await c.read(textPlaybackProvider).selectClass('chapter_01', 'B'),
        isFalse,
      );
      expect(playback.loads, isEmpty);
    });
  });

  test('a class still loading is resumed where it was saved, not at the '
      'zero the player shows meanwhile', () async {
    final user = FakeUserStateDataSource()
      ..savePosition('A', const Duration(seconds: 25));
    final (c, playback) = await _container(user: user);
    c.read(playbackProvider);
    playback.set(
      PlaybackState(
        currentLecture: await _Content().getLecture('A'),
        isLoading: true,
      ),
    );
    expect(
      await c.read(textPlaybackProvider).resumeClass('chapter_01', 'A'),
      const ReadingPlace('chapter_01', 'l2'),
    );
  });
}
