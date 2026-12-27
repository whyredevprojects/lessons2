import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts_lite.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import '../../text_shell.dart';
import '../../text_shell_plugin.dart';
import '../pages/chapter_reader_page.dart';
import '../pages/text_home_page.dart';

/// Tests never fetch fonts: text falls back to the test font. Call it from
/// a package's `flutter_test_config.dart`.
void disableFontFetching() =>
    GoogleFontsLite.config.allowRuntimeFetching = false;

/// A book whose every chapter is [text], with [alignments] on each (none
/// when null).
class FakeTextSource implements TextSource {
  FakeTextSource({
    required this.text,
    this.alignments,
    this.keys = const ['chapter_01', 'chapter_02'],
  });

  final Chapter text;
  final ChapterAlignments? alignments;
  final List<String> keys;

  @override
  Future<List<String>> chapterKeys() async => keys;

  @override
  Future<Chapter> chapter(String key) async => text;

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async => alignments;
}

/// A catalog with every class asked for (an mp3 each, 1000 s), except
/// [missing] ones.
class FakeContent implements ContentDataSource {
  FakeContent({this.missing = const {}});

  /// Classes not in the catalog.
  final Set<String> missing;

  /// Lookups held until completed (a slow catalog).
  final gates = <String, Completer<void>>{};

  @override
  Future<Lecture> getLecture(String id) async {
    await gates[id]?.future;
    return _lectureOf(id);
  }

  Lecture _lectureOf(String id) => missing.contains(id)
      ? throw StateError('no $id')
      : Lecture(
          id: id,
          title: id,
          durationSeconds: 1000,
          representations: [
            MediaRepresentation(
              id: '${id}_a',
              url: 'u/$id',
              type: 'audio/mpeg',
            ),
          ],
        );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A player that "plays" at once from where it is loaded; a test moves it
/// with [at], [pauseNow] and [loading].
class FakeReaderPlayback extends PlaybackNotifier {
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
    state = PlaybackState(
      currentLecture: lecture,
      isPlaying: startPlaying,
      position: startAt ?? Duration.zero,
    );
  }

  @override
  Future<void> seek(Duration position) async =>
      state = state.copyWith(position: position);

  @override
  Future<void> play() async => state = state.copyWith(isPlaying: true);

  void at(Duration position) => state = state.copyWith(position: position);

  void pauseNow() => state = state.copyWith(isPlaying: false);

  void loading(bool on) => state = state.copyWith(isLoading: on);
}

/// A container for the reader on [text], arranged by [layout], with
/// [plugins]: the shell's overrides, a fake
/// player ([FakeReaderPlayback]), catalog ([FakeContent]), downloads and
/// user state. [chapterKeys] are the book's chapters (each [text]).
/// [prefs] seeds the settings store by key (extensions' preferences). With [playing], that class is already loaded, started
/// away from the text. [player] makes the fake player (a subclass that,
/// say, lands seeks later). The caller disposes it.
Future<ProviderContainer> readerTestContainer({
  required Chapter text,
  ChapterAlignments? alignments,
  List<String> chapterKeys = const ['chapter_01', 'chapter_02'],
  ReadingPlace? lastRead,
  Map<String, Object> prefs = const {},
  FakeDownloadService? downloads,
  FakeUserStateDataSource? userState,
  ContentDataSource? content,
  (String, Duration)? playing,
  TextLayout layout = const PlainTextLayout(),
  List<ReaderPlugin> plugins = const [],
  List<Override> overrides = const [],
  FakeReaderPlayback Function() player = FakeReaderPlayback.new,
}) async {
  final fakeDownloads = downloads ?? FakeDownloadService();
  final settings = MemoryTextSettingsStore();
  await settings.write(TextSettings(lastRead: lastRead));
  for (final MapEntry(:key, :value) in prefs.entries) {
    await settings.writeValue(key, value);
  }
  final container = ProviderContainer(
    overrides: [
      ...textShellOverrides(
        source: FakeTextSource(
          text: text,
          alignments: alignments,
          keys: chapterKeys,
        ),
        settings: settings,
        title: (_) => 'T',
        layout: layout,
        plugins: plugins,
      ),
      contentDataSourceProvider.overrideWithValue(content ?? FakeContent()),
      playbackProvider.overrideWith(player),
      downloadServiceProvider.overrideWithValue(fakeDownloads),
      userStateDataSourceProvider.overrideWithValue(
        userState ?? FakeUserStateDataSource(),
      ),
      allDownloadsProvider.overrideWith((ref) => fakeDownloads.watchAll()),
      ...overrides,
    ],
  );
  if (playing != null) {
    final (id, at) = playing;
    await container
        .read(playbackProvider.notifier)
        .load(
          await container.read(contentDataSourceProvider).getLecture(id),
          startAt: at,
        );
  }
  return container;
}

/// The reader on chapter [chapterKey] of [container]'s book, opened at
/// [lineId], with the player area's intro offer under it. [themed] uses
/// the shell's themes (the saved look), else the default theme.
class ReaderTestApp extends StatelessWidget {
  const ReaderTestApp({
    super.key,
    required this.container,
    this.chapterKey = 'chapter_01',
    this.lineId,
    this.themed = false,
  });

  final ProviderContainer container;
  final String chapterKey;
  final String? lineId;
  final bool themed;

  @override
  Widget build(BuildContext context) => UncontrolledProviderScope(
    // Riverpod's scope registers with its first container only, so each container gets its own.
    key: ObjectKey(container),
    container: container,
    child: Consumer(
      builder: (context, ref, _) {
        final t = themed
            ? textShellThemes(ref.watch(appearanceModeProvider))
            : null;
        return MaterialApp(
          theme: t?.theme,
          darkTheme: t?.darkTheme,
          themeMode: t?.themeMode ?? ThemeMode.system,
          home: Scaffold(
            body: ChapterReaderPage(chapterKey: chapterKey, lineId: lineId),
            bottomNavigationBar: const FromStartBar(),
          ),
        );
      },
    ),
  );
}

/// The book's home (the continue card and the contents) of [container]'s
/// book. A chapter it opens is not built: its location is reported to
/// [onOpen] (`/text/<key>?line=<id>`).
class ContentsTestApp extends StatefulWidget {
  const ContentsTestApp({super.key, required this.container, this.onOpen});

  final ProviderContainer container;
  final ValueChanged<String>? onOpen;

  @override
  State<ContentsTestApp> createState() => _ContentsTestAppState();
}

class _ContentsTestAppState extends State<ContentsTestApp> {
  late final _router = GoRouter(
    initialLocation: TextRoutes.home,
    routes: [
      GoRoute(
        path: TextRoutes.home,
        builder: (_, _) => const Scaffold(body: TextHomePage()),
        routes: [
          GoRoute(
            path: ':key',
            builder: (_, state) {
              widget.onOpen?.call(state.uri.toString());
              return const SizedBox();
            },
          ),
        ],
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => UncontrolledProviderScope(
    container: widget.container,
    child: MaterialApp.router(routerConfig: _router),
  );
}
