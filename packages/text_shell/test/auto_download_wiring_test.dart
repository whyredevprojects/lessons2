import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/pages/chapter_reader_page.dart';
import 'package:text_shell/text_shell.dart';

/// The text shell's scaffold starts app_core's automatic downloads, and
/// their look-ahead follows this shell's "next" (the teacher's next class
/// on the followed chapter, stopping at its end), not the catalog walk.

ChapterAlignmentsLecture _l(String id, String series) =>
    ChapterAlignmentsLecture(
      id: id,
      url: 'u/$id',
      title: id,
      seriesId: series,
      series: 'S$series',
      part: '',
      durationSeconds: 600,
      alignment: '',
    );

// Teacher 0 reads w1, w2, w3 on the chapter; teacher 37's m1 sits between
// them. The catalog would put m1 after w1 (and more after w3).
final _lectures = [_l('w1', '0'), _l('m1', '37'), _l('w2', '0'), _l('w3', '0')];

final _alignments = ChapterAlignments(
  chapter: 'chapter_01',
  lectures: _lectures,
  lines: [
    ChapterAlignmentsLine(
      lineId: 'l1',
      refs: [
        for (var i = 0; i < _lectures.length; i++)
          ChapterAlignmentsRef(
            lecture: i,
            startSeconds: 0,
            endSeconds: 5,
            confidence: 1,
          ),
      ],
    ),
  ],
);

class _Source implements TextSource {
  @override
  Future<List<String>> chapterKeys() async => ['chapter_01'];

  @override
  Future<Chapter> chapter(String key) async => [
    TextNode(children: [const TextLine(id: 'l1', text: 'שורה א')]),
  ];

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async =>
      key == 'chapter_01' ? _alignments : null;
}

Lecture _lecture(String id) => Lecture(
  id: id,
  title: id,
  durationSeconds: 600,
  // In the catalog tree: the default walk would ask the tag's children.
  parentId: 'tag',
  representations: [
    MediaRepresentation(id: '${id}_r', url: 'https://x/$id.mp3', type: 'audio'),
  ],
);

/// Serves lectures; records any other (catalog-walk) call, which fails.
class _Content implements ContentDataSource {
  final catalogCalls = <Symbol>[];

  @override
  Future<Lecture> getLecture(String id) async => _lecture(id);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    catalogCalls.add(invocation.memberName);
    return super.noSuchMethod(invocation);
  }
}

class _UserState implements UserStateDataSource {
  _UserState(this.current);

  AppSettings current;
  final _settings = StreamController<AppSettings>.broadcast();

  @override
  AppSettings get appSettings => current;
  @override
  Future<void> updateAppSettings(AppSettings settings) async {
    current = settings;
    _settings.add(settings);
  }

  @override
  Stream<AppSettings> watchAppSettings() => _settings.stream;
  @override
  Future<List<CompletionItem>> getCompletions() async => const [];
  @override
  Stream<List<CompletionItem>> watchCompletions() => const Stream.empty();
  @override
  Future<PlaybackPositionItem?> getPlaybackPosition(String lectureId) async =>
      null;
  @override
  Future<void> savePlaybackPosition(
    String lectureId,
    Duration position, {
    required Duration duration,
  }) async {}
  @override
  Future<void> recordRecent(UserTarget target, String displayTitle) async {}
  @override
  Stream<List<RecentItem>> watchRecents() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The real player, counting the shell's restoreLast() calls.
class _Playback extends PlaybackNotifier {
  static int restoreCalls = 0;

  @override
  Future<void> restoreLast() async => restoreCalls++;
}

class _Harness {
  final player = FakeAudioPlayerPort();
  final downloads = FakeDownloadService();
  final content = _Content();
  late final ProviderContainer container;

  Future<void> pump(WidgetTester tester, {bool autoDownload = true}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    _Playback.restoreCalls = 0;
    final settings = MemoryTextSettingsStore();
    await settings.write(
      const TextSettings(lastRead: ReadingPlace('chapter_01')),
    );
    container = ProviderContainer(
      overrides: [
        ...textShellOverrides(
          source: _Source(),
          settings: settings,
          title: 'T',
        ),
        contentDataSourceProvider.overrideWithValue(content),
        userStateDataSourceProvider.overrideWithValue(
          _UserState(
            AppSettings(
              autoDownload: autoDownload,
              autoDownloadLookAhead: 3,
              autoDownloadMaxKept: 10,
            ),
          ),
        ),
        audioPlayerPortProvider.overrideWithValue(player),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        playbackProvider.overrideWith(_Playback.new),
        downloadServiceProvider.overrideWithValue(downloads),
        allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
        downloadSettingsRepositoryProvider.overrideWithValue(
          FakeDownloadSettingsRepository(),
        ),
        downloadsSupportedProvider.overrideWithValue(true),
        autoDownloadThresholdProvider.overrideWithValue(
          const Duration(seconds: 1),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: container.read(textRouterProvider),
        ),
      ),
    );
    await _settle(tester);
  }

  /// Plays [id] for [ms] of audio in 200 ms updates.
  Future<void> listen(WidgetTester tester, String id, {int ms = 1400}) async {
    await tester.runAsync(() async {
      await container
          .read(playbackProvider.notifier)
          .load(_lecture(id), _lecture(id).representations.first);
      player.emitProcessingState(AudioProcessingState.ready);
      player.emitPlaying(true);
      for (var p = 0; p <= ms; p += 200) {
        player.emitPosition(Duration(milliseconds: p));
      }
      await pumpEventQueue();
    });
    await _settle(tester);
  }

  List<String> get autoRequested => [
    for (final r in downloads.requests)
      if (r.auto) r.id,
  ];
}

/// Lets async work finish while downloads in progress spin (never settles).
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('restoreLast is called once when the scaffold mounts', (
    tester,
  ) async {
    final h = _Harness();
    await h.pump(tester);
    expect(find.byType(ChapterReaderPage), findsOneWidget);
    expect(_Playback.restoreCalls, 1);

    // Rebuilds and tab switches don't restore again.
    await tester.tap(find.text('Classes'));
    await _settle(tester);
    await tester.tap(find.text('Text'));
    await _settle(tester);
    expect(_Playback.restoreCalls, 1);
  });

  testWidgets('past the threshold, downloads the class and the next ones by '
      "the text shell's next, not the catalog walk", (tester) async {
    final h = _Harness();
    await h.pump(tester);

    // Below the threshold nothing is downloaded.
    await h.listen(tester, 'w1', ms: 400);
    expect(h.autoRequested, isEmpty);

    await h.listen(tester, 'w1');
    // Look-ahead 3, but the chapter ends after w3; m1 (another teacher, the
    // catalog's next) is skipped.
    expect(h.autoRequested, ['w1', 'w2', 'w3']);
    expect(
      h.content.catalogCalls,
      isEmpty,
      reason: 'the catalog tree walk must not be used',
    );
    expect(h.container.read(autoDownloadControllerProvider), {
      'w1',
      'w2',
      'w3',
    });
  });

  testWidgets('with automatic downloads off, playing downloads nothing', (
    tester,
  ) async {
    final h = _Harness();
    await h.pump(tester, autoDownload: false);
    await h.listen(tester, 'w1');
    expect(h.downloads.requests, isEmpty);
  });
}
