import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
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

/// The shared in-memory user state (saved positions default to zero
/// length).
typedef MemoryUserState = FakeUserStateDataSource;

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
