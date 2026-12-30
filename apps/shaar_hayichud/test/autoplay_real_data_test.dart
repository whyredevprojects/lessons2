// Autoplay next on the real bundled data, through the real PlaybackNotifier,
// TextPlayback and TextNextLectureResolver (a fake audio port).
import 'package:app_shell/app_shell.dart';
import 'package:app_shell/app_shell_testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shaar_hayichud/shaar_hayichud.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell.dart';

import 'bundled_snapshot.dart';

class _Player extends FakeAudioPlayerPort {
  @override
  Future<void> setSource(
    Uri uri, {
    required String mediaId,
    required String title,
    String? album,
  }) async {
    await super.setSource(uri, mediaId: mediaId, title: title, album: album);
    emitProcessingState(AudioProcessingState.ready);
  }
}

void main() {
  final content = ShaarHayichudContent.fromCatalog(
    parseCatalog(readBundledSnapshot('catalog.json')),
  );

  ({ProviderContainer c, _Player player}) setUpApp() {
    final player = _Player();
    final source = PublishedTextSource(
      bundled: (path) async {
        try {
          return readBundledSnapshot(path);
        } on Object {
          return null;
        }
      },
      cache: MemoryTextCache(),
      client: MockClient((_) async => http.Response('', 404)),
    );
    final c = ProviderContainer(
      overrides: [
        audioPlayerPortProvider.overrideWithValue(player),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        userStateDataSourceProvider.overrideWithValue(
          FakeUserStateDataSource(),
        ),
        downloadServiceProvider.overrideWithValue(FakeDownloadService()),
        contentDataSourceProvider.overrideWithValue(
          ShaarHayichudContentDataSource(content),
        ),
        textSourceProvider.overrideWithValue(source),
        nextLectureResolverProvider.overrideWith(TextNextLectureResolver.new),
      ],
    );
    addTearDown(c.dispose);
    return (c: c, player: player);
  }

  /// Plays [lecture] (an index of [key]'s alignments) from its last line on
  /// the chapter (chosen in the reader, as the user does) and lets it end.
  Future<({ProviderContainer c, _Player player, Duration total})> playToEndApp(
    String key,
    int lecture,
  ) async {
    final app = setUpApp();
    final data = (await app.c.read(chapterAlignmentsProvider(key).future))!;
    final line = data.lines.lastWhere(
      (l) => l.refs.any((r) => r.lecture == lecture),
    );
    // Play the line with this class chosen (as if picked in the reader).
    await app.c
        .read(textPlaybackProvider)
        .selectClass(key, data.lectures[lecture].id);
    await pumpEventQueue();
    await app.c.read(textPlaybackProvider).playLine(key, data, line.lineId);
    await pumpEventQueue();
    expect(
      app.c.read(playbackProvider).currentLecture?.id,
      data.lectures[lecture].id,
    );
    final total = Duration(
      milliseconds: (data.lectures[lecture].durationSeconds! * 1000).round(),
    );
    app.player.emitPosition(total);
    app.player.emitProcessingState(AudioProcessingState.completed);
    await pumpEventQueue(times: 50);
    return (c: app.c, player: app.player, total: total);
  }

  /// The class loaded after [playToEndApp].
  Future<String?> playToEnd(String key, int lecture) async =>
      (await playToEndApp(
        key,
        lecture,
      )).c.read(playbackProvider).currentLecture?.id;

  test('chapter 17: Walters part 7 (59) goes on to part 8 (60) across the '
      'line no Walters class reads', () async {
    expect(
      await playToEnd('chapter_17', 6),
      '60 - Chap- 17-8 Igullim-Yosher.mp3',
    );
  });

  test(
    'every class on every chapter goes on to its next in the chapter',
    () async {
      final keys = parseIndexListing(
        readBundledSnapshot('alignments/chapters/index.json'),
      ).items.map((i) => i.id);
      final failures = <String>[];
      var checked = 0;
      for (final key in keys) {
        final data = parseChapterAlignments(
          readBundledSnapshot('alignments/chapters/$key.json'),
        );
        for (var i = 0; i < data.lectures.length; i++) {
          final n = data.nextInSeries(i);
          if (n == null) continue;
          checked++;
          final got = await playToEnd(key, i);
          if (got != data.lectures[n].id) {
            failures.add(
              '$key[$i] ${data.lectures[i].id} -> got $got, '
              'want ${data.lectures[n].id}',
            );
          }
        }
      }
      // ignore: avoid_print
      print('checked $checked; failures:\n${failures.join('\n')}');
      expect(failures, isEmpty);
    },
    timeout: const Timeout(Duration(minutes: 10)),
  );

  test('a class read across two chapters, played from its first chapter, '
      'goes on to the next class in the chapter where it ends', () async {
    // 214 reads chapter 41 (0-1014 s), then chapter 42 (1050-1826 s), where
    // 215 follows it. Followed in chapter 41 (a line tapped there), it is
    // the teacher's last class on chapter 41.
    final data = parseChapterAlignments(
      readBundledSnapshot('alignments/chapters/chapter_41.json'),
    );
    final at = data.lectures.indexWhere((l) => l.id.startsWith('214 '));
    expect(await playToEnd('chapter_41', at), '215 Tape46-Side2-ch 42.mp3');
  });

  test(
    'with no next class, playback stops at the end of the finished class',
    () async {
      // 61 is the last Walters class on chapter 17.
      final app = await playToEndApp('chapter_17', 8);
      final s = app.c.read(playbackProvider);
      expect(s.currentLecture?.id, '61 - Chap- 17-9 Igullim-Yosher (End).mp3');
      expect(s.isPlaying, isFalse);
      expect(
        app.player.seekCalls.last,
        isNot(Duration.zero),
        reason: 'parked back at the start: ${app.player.seekCalls}',
      );
      expect(s.position, app.total);
    },
  );
}
