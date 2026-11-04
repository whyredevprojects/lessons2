import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline/offline.dart';

/// Shared test doubles for app_shell widget tests.

Lecture lec(String id, {double durationSeconds = 600, bool media = true}) =>
    Lecture(
      id: id,
      title: 'Class $id',
      durationSeconds: durationSeconds,
      representations: [
        if (media)
          MediaRepresentation(
            id: '${id}_r',
            url: 'https://x/$id.mp3',
            type: 'audio/mpeg',
          ),
      ],
    );

/// A finished (or [inProgress]) download record for [id].
DownloadedLecture record(
  String id, {
  bool auto = false,
  bool inProgress = false,
  int day = 1,
}) => DownloadedLecture(
  lectureId: id,
  title: 'Class $id',
  filePath: inProgress ? '' : '/$id',
  downloadedAt: DateTime(2026, 1, day),
  taskId: inProgress ? 'task-$id' : null,
  progress: inProgress ? 0 : 1,
  isAuto: auto,
);

/// A catalog of [lectures]; [getLecture] throws for unknown ids. Everything
/// else the pages ask for fails (pages show their error state).
class FakeContent implements ContentDataSource {
  FakeContent(Iterable<Lecture> lectures)
    : lectures = {for (final l in lectures) l.id: l};

  final Map<String, Lecture> lectures;
  final requested = <String>[];

  @override
  Future<Lecture> getLecture(String lectureId) async {
    requested.add(lectureId);
    final l = lectures[lectureId];
    if (l == null) throw StateError('no class $lectureId');
    return l;
  }

  @override
  Future<HomeData> getHomeData() async => throw StateError('no home');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Never>.error(StateError('not in this test'));
}

/// "Next" by a fixed map; records each call.
class MapResolver implements NextLectureResolver {
  MapResolver(this.next);

  final Map<String, Lecture> next;
  final calls = <String>[];

  @override
  Future<(Lecture, String?)?> findNext(
    Lecture finished, {
    String? seriesId,
  }) async {
    calls.add(finished.id);
    final n = next[finished.id];
    return n == null ? null : (n, seriesId);
  }
}

/// A [UserStateDataSource] held in memory, with live settings and saved
/// positions; records [saves].
class MemoryUserState implements UserStateDataSource {
  MemoryUserState({AppSettings settings = const AppSettings()})
    : current = settings;

  AppSettings current;
  final _settings = StreamController<AppSettings>.broadcast();
  final _positionChanges = StreamController<String>.broadcast();
  final positions = <String, PlaybackPositionItem>{};
  final saves = <({String id, Duration position, Duration duration})>[];

  void savePosition(String id, Duration position, {Duration? duration}) =>
      positions[id] = PlaybackPositionItem(
        lectureId: id,
        position: position,
        duration: duration ?? Duration.zero,
        updatedAt: DateTime(2026),
      );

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
  Future<PlaybackPositionItem?> getPlaybackPosition(String lectureId) async =>
      positions[lectureId];

  @override
  Stream<PlaybackPositionItem?> watchPlaybackPosition(String lectureId) async* {
    yield positions[lectureId];
    yield* _positionChanges.stream
        .where((id) => id == lectureId)
        .map((id) => positions[id]);
  }

  @override
  Future<void> savePlaybackPosition(
    String lectureId,
    Duration position, {
    required Duration duration,
  }) async {
    saves.add((id: lectureId, position: position, duration: duration));
    savePosition(lectureId, position, duration: duration);
    _positionChanges.add(lectureId);
  }

  @override
  Future<void> clearPlaybackPosition(String lectureId) async {
    positions.remove(lectureId);
    _positionChanges.add(lectureId);
  }

  @override
  Stream<bool> watchFavorite(UserTarget target) => Stream.value(false);
  @override
  Stream<List<FavoriteItem>> watchFavorites() => Stream.value(const []);
  @override
  Stream<bool> watchRecent(UserTarget target) => Stream.value(false);
  @override
  Stream<List<RecentItem>> watchRecents() => Stream.value(const []);
  @override
  Future<List<RecentItem>> getRecentItems() async => const [];
  @override
  Future<void> recordRecent(UserTarget target, String displayTitle) async {}
  @override
  Stream<bool> watchCompleted(String lectureId) => Stream.value(false);
  @override
  Future<void> markCompleted(
    String lectureId, {
    required int durationSeconds,
  }) async {}
  @override
  Future<List<CompletionItem>> getCompletions() async => const [];
  @override
  Stream<List<CompletionItem>> watchCompletions() => Stream.value(const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A player that does nothing: for pages that don't play.
class StubPlayback extends PlaybackNotifier {
  @override
  PlaybackState build() => const PlaybackState();

  @override
  Future<void> restoreLast() async {}
}

/// Lets transitions finish while downloads in progress spin (never
/// settles).
Future<void> settle(WidgetTester tester, {int frames = 10}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// A phone-sized view, reset after the test.
void phoneView(WidgetTester tester, {double width = 390}) {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
