import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app_core/app_core.dart';

import '../library_config.dart';
import '../plugin/lecture_page_plugin.dart';
import '../router/library_paths.dart';
import '../router/navigation_utils.dart';
import '../widgets/audio_version_line.dart';
import '../widgets/download_actions.dart';
import '../widgets/hidden_player.dart';
import '../widgets/lecture_links.dart';
import '../widgets/main_scaffold.dart';
import '../widgets/page_actions.dart';
import '../widgets/share_class.dart';
import '../widgets/sleep_timer.dart';
import 'missing_content_actions.dart';

class LecturePage extends StatelessWidget {
  final String lectureId;

  /// A time in it that a link is to, which the page offers to play from.
  final Duration? at;

  const LecturePage({super.key, required this.lectureId, this.at});

  // Keyed by class: following autoplay replaces the page in place, and the
  // next class starts with a state of its own.
  @override
  Widget build(BuildContext context) =>
      _LecturePage(key: ValueKey(lectureId), lectureId: lectureId, at: at);
}

class _LecturePage extends ConsumerStatefulWidget {
  const _LecturePage({super.key, required this.lectureId, this.at});

  final String lectureId;
  final Duration? at;

  @override
  ConsumerState<_LecturePage> createState() => _LecturePageState();
}

class _LecturePageState extends ConsumerState<_LecturePage> {
  String get lectureId => widget.lectureId;

  /// The link's time, until it is played from.
  late Duration? _at = widget.at;

  @override
  void didUpdateWidget(_LecturePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _at = widget.at;
  }

  /// [LecturePageScope.position].
  final _position = ValueNotifier<Duration?>(null);

  // Kept for dispose, where ref can no longer be used.
  late final HiddenPlayers _hiddenPlayers;

  @override
  void initState() {
    super.initState();
    _hiddenPlayers = ref.read(hiddenPlayersProvider.notifier);
    ref.listenManual(
      playbackProvider.select(
        (s) => s.currentLecture?.id == lectureId ? s.position : null,
      ),
      (_, position) => _position.value = position,
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _position.dispose();
    // Not now: providers can't change while the tree is being torn down.
    final (players, id) = (_hiddenPlayers, lectureId);
    if (_playerHidden) {
      Future.microtask(() => players.show(id));
    }
    super.dispose();
  }

  bool _playerHidden = false;

  void _onPlayerHidden(VoidCallback? show) {
    // After the frame: this can come from the page's own layout.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _playerHidden = show != null;
      show == null
          ? _hiddenPlayers.show(lectureId)
          : _hiddenPlayers.hide(lectureId, show);
    });
  }

  void _playFrom(Lecture lecture, Duration at) {
    final playback = ref.read(playbackProvider);
    final notifier = ref.read(playbackProvider.notifier);
    // Seek only within a class that is actually loaded: one still loading,
    // or whose load failed, is loaded again at the new start.
    if (playback.currentLecture?.id == lecture.id &&
        !playback.isLoading &&
        playback.error == null) {
      notifier.playFrom(at);
    } else {
      notifier.load(lecture, startAt: at);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Built apart from the page around them, which follows the player: the
    // same tabs while it ticks.
    final plugins = ref.watch(
      libraryConfigProvider.select((c) => c.lecturePagePlugins),
    );
    final lecture = plugins.isEmpty
        ? null
        : ref.watch(lectureProvider(lectureId)).value;
    final tabs = <LectureTab>[];
    final links = <LectureLink>[];
    if (lecture != null) {
      final scope = LecturePageScope(
        lecture: lecture,
        position: _position,
        playFrom: (at) => _playFrom(lecture, at),
      );
      for (final plugin in plugins) {
        tabs.addAll(plugin.tabs(ref, scope));
        links.addAll(plugin.links(ref, scope));
      }
    }
    return Consumer(
      builder: (context, ref, _) => _page(context, ref, tabs, links),
    );
  }

  Widget? _notice(Lecture lecture, {required bool isExtraContent}) {
    final at = switch (_at) {
      final at? when at.inSeconds < lecture.durationSeconds => at,
      _ => null,
    };
    if (at == null) return isExtraContent ? const ExtraContentNotice() : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (isExtraContent) const ExtraContentNotice(),
        PlayFromButton(
          at,
          onPressed: () {
            setState(() => _at = null);
            _playFrom(lecture, at);
          },
        ),
      ],
    );
  }

  Widget _page(
    BuildContext context,
    WidgetRef ref,
    List<LectureTab> tabs,
    List<LectureLink> links,
  ) {
    // Autoplay moved on from this class: follow it, but only while this
    // page is the one on screen (not in a tab in the background, not under
    // Downloads), and in place, so Back still goes where it went before.
    ref.listen(playbackProvider, (previous, next) {
      final wasCurrentLecture = previous?.currentLecture?.id == lectureId;
      final newLectureId = next.currentLecture?.id;
      // The next part of a playlist is no reason to leave what is open.
      if (wasCurrentLecture &&
          next.part == null &&
          newLectureId != null &&
          newLectureId != lectureId &&
          isTopPage(context)) {
        context.replace(LibraryPaths.lecture(newLectureId));
      }
    });

    final lectureAsync = ref.watch(lectureProvider(lectureId));
    final isExtraContent =
        ref
            .watch(isEffectivelyExtraProvider(UserTarget.lecture(lectureId)))
            .value ??
        false;
    final favAsync = ref.watch(
      isFavoritedProvider(UserTarget.lecture(lectureId)),
    );
    final isRecentAsync = ref.watch(
      isRecentProvider(UserTarget.lecture(lectureId)),
    );
    final isCompletedAsync = ref.watch(isLectureCompletedProvider(lectureId));
    // Only this class's playback state: another class's position ticks
    // must not rebuild the page.
    final live = ref.watch(
      playbackProvider.select(
        (s) => s.currentLecture?.id == lectureId ? s : null,
      ),
    );
    final speed = ref.watch(playbackProvider.select((s) => s.speed));
    final savedPosAsync = ref.watch(playbackPositionProvider(lectureId));
    final autoplayNext = ref.watch(autoplayNextProvider);

    final isCurrentLecture = live != null;
    final isCurrentlyPlaying = live?.isPlaying ?? false;

    final notifier = ref.read(playbackProvider.notifier);
    final classLinks = ref.watch(libraryConfigProvider).classLinks;

    return PageScaffold(
      pageId: PageId.lecture,
      body: lectureAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(
          error: e is ContentNotFoundException && classLinks != null
              ? context.l10n.classNotHere
              : e,
          onRetry: () => ref.invalidate(lectureProvider(lectureId)),
          actions: missingContentActions(
            context: context,
            ref: ref,
            error: e,
            target: UserTarget.lecture(lectureId),
            isFavorited: favAsync.value ?? false,
            isRecent: isRecentAsync.value ?? false,
            page: classLinks?.of(lectureId, context.l10n),
          ),
        ),
        data: (lecture) {
          final downloadButton = LectureDownloadButton(
            lectureId: lectureId,
            lecture: lecture,
          );

          final Duration position;
          final Duration duration;
          final VoidCallback? onStop;
          final VoidCallback? onSkipForward;
          final VoidCallback? onSkipBackward;
          final ValueChanged<Duration>? onSeek;
          final ValueChanged<double>? onSetSpeed;

          if (live != null) {
            position = live.position;
            duration = live.duration;
            onStop = notifier.stop;
            onSkipForward = notifier.skipForward;
            onSkipBackward = notifier.skipBackward;
            onSeek = notifier.seek;
            onSetSpeed = notifier.setSpeed;
          } else {
            final saved = savedPosAsync.value;
            position = saved?.position ?? Duration.zero;
            final total = savedDisplayDuration(saved, lecture);
            final savedPositions = ref.read(savedPositionsProvider);
            duration = total;
            onStop = null;
            onSetSpeed = null;
            onSeek = (newPos) =>
                savedPositions.seek(lectureId, newPos, duration: total);
            onSkipForward = () => savedPositions.skip(
              lectureId,
              from: position,
              delta: PlaybackNotifier.skipAmount,
              total: total,
            );
            onSkipBackward = () => savedPositions.skip(
              lectureId,
              from: position,
              delta: -PlaybackNotifier.skipAmount,
              total: total,
            );
          }

          return LectureScreen(
            tabs: tabs,
            onPlayerHidden: _onPlayerHidden,
            playerNote: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (links.isNotEmpty) LectureLinks(links),
                AudioVersionLine(lecture: lecture),
                ClassActions(
                  lecture,
                  // Beside them: a row of its own would push the tabs down.
                  first: [
                    if (classLinks != null) ShareClassButton(lecture),
                    SleepTimerButton(enabled: isCurrentLecture),
                  ],
                ),
              ],
            ),
            lecture: lecture,
            notice: _notice(lecture, isExtraContent: isExtraContent),
            isFavorited: favAsync.value,
            isPlaying: isCurrentlyPlaying,
            isLoading: live?.isLoading ?? false,
            isCurrentLecture: isCurrentLecture,
            position: position,
            duration: duration,
            speed: speed,
            onPlayPause: () {
              if (live != null) {
                live.isPlaying ? notifier.pause() : notifier.play();
              } else {
                playLecture(ref, lecture);
              }
            },
            onToggleFavorite: () {
              if (favAsync.isLoading) return;
              final target = UserTarget.lecture(lectureId);
              final favNotifier = ref.read(favoritesProvider.notifier);
              if (favAsync.value ?? false) {
                favNotifier.remove(target);
              } else {
                favNotifier.add(target, lecture.title);
              }
            },
            onResourceTapped: (resource) async {
              final uri = Uri.tryParse(resource.url);
              if (uri != null) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            onStop: onStop,
            onSkipForward: onSkipForward,
            onSkipBackward: onSkipBackward,
            onSeek: onSeek,
            onSetSpeed: onSetSpeed,
            downloadButton: downloadButton,
            autoplayNext: autoplayNext,
            onToggleAutoplay: () =>
                ref.read(autoplayNextProvider.notifier).toggle(),
            isCompleted: isCompletedAsync.value,
            onToggleCompleted: () {
              final userState = ref.read(userStateDataSourceProvider);
              if (isCompletedAsync.value ?? false) {
                userState.markUncompleted(lectureId);
              } else {
                final durationSec = lecture.durationSeconds.round();
                userState.markCompleted(
                  lectureId,
                  durationSeconds: durationSec,
                );
              }
            },
          );
        },
      ),
    );
  }
}
