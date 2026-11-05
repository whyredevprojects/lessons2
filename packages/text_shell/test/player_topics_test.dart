import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

const _lecture = Lecture(id: 'a', title: 'Class A', durationSeconds: 600);

class _Playback extends PlaybackNotifier {
  _Playback(this.initial);
  final PlaybackState initial;
  final seeks = <Duration>[];

  @override
  PlaybackState build() => initial;

  @override
  Future<void> seek(Duration position) async {
    seeks.add(position);
    state = state.copyWith(position: position);
  }

  @override
  Future<void> play() async => state = state.copyWith(isPlaying: true);
}

class _Topics implements LectureTopicsSource {
  @override
  Future<LectureTopics?> topicsFor(String id) async => const LectureTopics([
    LectureTopic(title: 'Opening', start: Duration.zero),
    LectureTopic(title: 'Second point', start: Duration(seconds: 120)),
  ], note: 'Generated automatically.');
}

Future<_Playback> _pump(
  WidgetTester tester, {
  LectureTopicsSource? topics,
}) async {
  final playback = _Playback(
    const PlaybackState(
      currentLecture: _lecture,
      isPlaying: true,
      position: Duration(seconds: 130),
      duration: Duration(seconds: 600),
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        playbackProvider.overrideWith(() => playback),
        if (topics != null)
          lectureTopicsSourceProvider.overrideWithValue(topics),
      ],
      child: MaterialApp(
        home: Scaffold(bottomNavigationBar: PlaybackMiniPlayer(onTap: () {})),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return playback;
}

void main() {
  testWidgets('no topics: nothing extra in the player', (tester) async {
    await _pump(tester);
    expect(find.byKey(TestKeys.miniPlayer), findsOneWidget);
    expect(find.byKey(TestKeys.miniPlayerTopic), findsNothing);
    expect(find.byKey(TestKeys.showTopics), findsNothing);
  });

  testWidgets('topics: "Now" line, and a list that seeks', (tester) async {
    final playback = await _pump(tester, topics: _Topics());
    expect(find.text('Now: Second point'), findsOneWidget);

    await tester.tap(find.byKey(TestKeys.showTopics));
    await tester.pumpAndSettle();
    expect(find.byKey(TestKeys.topicsSheet), findsOneWidget);
    expect(find.text('2:00'), findsOneWidget);
    expect(find.text('Generated automatically.'), findsOneWidget);

    await tester.tap(find.text('Opening'));
    await tester.pumpAndSettle();
    expect(playback.seeks, [Duration.zero]);
    expect(find.text('Now: Opening'), findsOneWidget);
  });
}
