import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/src/utils/duration_utils.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';
import '../widgets/lecture_tabs_view.dart';
import '../widgets/seek_slider.dart';
import '../widgets/speed_menu.dart';

class LectureScreen extends StatefulWidget {
  final Lecture lecture;

  /// null while the favorite state is loading (shows disabled neutral icon).
  final bool? isFavorited;
  final bool isPlaying;
  final bool isLoading;
  // Set when this lecture is the currently loaded one
  final bool isCurrentLecture;
  final Duration? position;
  final Duration duration;
  final double speed;
  final VoidCallback onPlayPause;
  final VoidCallback onToggleFavorite;
  final ValueChanged<Resource> onResourceTapped;
  final VoidCallback? onStop;
  final VoidCallback? onSkipForward;
  final VoidCallback? onSkipBackward;
  final ValueChanged<Duration>? onSeek;
  final ValueChanged<double>? onSetSpeed;
  final Widget? downloadButton;
  final bool autoplayNext;
  final VoidCallback? onToggleAutoplay;

  /// null while the completion state is loading (shows disabled icon).
  final bool? isCompleted;
  final VoidCallback? onToggleCompleted;

  /// Shown first in the body (e.g. an [ExtraContentNotice]).
  final Widget? notice;

  /// Shown right under the player (e.g. an [AudioVersionNote]).
  final Widget? playerNote;

  /// What the app adds about the class, in tabs under the player (beside it
  /// on a wide screen). With none the page has no tab bar.
  final List<LectureTab> tabs;

  /// With [tabs], told when play / pause scrolls out of view (see
  /// [LectureTabsView.onPlayerHidden]).
  final ValueChanged<VoidCallback?>? onPlayerHidden;

  const LectureScreen({
    super.key,
    required this.lecture,
    this.isFavorited,
    this.isPlaying = false,
    this.isLoading = false,
    this.isCurrentLecture = false,
    this.position,
    this.duration = Duration.zero,
    this.speed = 1.0,
    required this.onPlayPause,
    required this.onToggleFavorite,
    required this.onResourceTapped,
    this.onStop,
    this.onSkipForward,
    this.onSkipBackward,
    this.onSeek,
    this.onSetSpeed,
    this.downloadButton,
    this.autoplayNext = false,
    this.onToggleAutoplay,
    this.isCompleted,
    this.onToggleCompleted,
    this.notice,
    this.playerNote,
    this.tabs = const [],
    this.onPlayerHidden,
  });

  @override
  State<LectureScreen> createState() => _LectureScreenState();
}

class _LectureScreenState extends State<LectureScreen> {
  final _playButtonKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final screenSize = screenSizeOf(context);
    final hPad = horizontalPaddingFor(screenSize);
    final lecture = widget.lecture;
    final notice = widget.notice;
    final info = _LectureInfo(
      playButtonKey: _playButtonKey,
      playerNote: widget.playerNote,
      lecture: lecture,
      isFavorited: widget.isFavorited,
      isPlaying: widget.isPlaying,
      isLoading: widget.isLoading,
      isCurrentLecture: widget.isCurrentLecture,
      position: widget.position,
      duration: widget.duration,
      speed: widget.speed,
      onPlayPause: widget.onPlayPause,
      onToggleFavorite: widget.onToggleFavorite,
      onStop: widget.onStop,
      onSkipForward: widget.onSkipForward,
      onSkipBackward: widget.onSkipBackward,
      onSeek: widget.onSeek,
      onSetSpeed: widget.onSetSpeed,
      downloadButton: widget.downloadButton,
      autoplayNext: widget.autoplayNext,
      onToggleAutoplay: widget.onToggleAutoplay,
      isCompleted: widget.isCompleted,
      onToggleCompleted: widget.onToggleCompleted,
    );
    final resources = _ResourcesPanel(
      lecture: lecture,
      onResourceTapped: widget.onResourceTapped,
    );

    if (widget.tabs.isNotEmpty) {
      return LectureTabsView(
        tabs: widget.tabs,
        playButtonKey: _playButtonKey,
        onPlayerHidden: widget.onPlayerHidden,
        lead: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (notice != null) ...[notice, const SizedBox(height: 16)],
            info,
            if (lecture.resources.isNotEmpty) ...[
              const SizedBox(height: 24),
              resources,
            ],
          ],
        ),
      );
    }

    if (screenSize == ScreenSize.expanded && lecture.resources.isNotEmpty) {
      return ContentConstraint(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(hPad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (notice != null) ...[notice, const SizedBox(height: 16)],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: info),
                  const SizedBox(width: 32),
                  Expanded(flex: 2, child: resources),
                ],
              ),
            ],
          ),
        ),
      );
    }

    // Compact / medium — single column; also expanded with no resources
    return ContentConstraint(
      child: ListView(
        padding: EdgeInsets.all(hPad),
        children: [
          if (notice != null) ...[notice, const SizedBox(height: 16)],
          info,
          if (lecture.resources.isNotEmpty) ...[
            const SizedBox(height: 24),
            resources,
          ],
        ],
      ),
    );
  }
}

class _LectureInfo extends StatelessWidget {
  final Lecture lecture;
  final bool? isFavorited;
  final bool isPlaying;
  final bool isLoading;
  final bool isCurrentLecture;
  final Duration? position;
  final Duration duration;
  final double speed;
  final VoidCallback onPlayPause;
  final VoidCallback onToggleFavorite;
  final VoidCallback? onStop;
  final VoidCallback? onSkipForward;
  final VoidCallback? onSkipBackward;
  final ValueChanged<Duration>? onSeek;
  final ValueChanged<double>? onSetSpeed;
  final Widget? downloadButton;
  final bool autoplayNext;
  final VoidCallback? onToggleAutoplay;
  final bool? isCompleted;
  final VoidCallback? onToggleCompleted;

  final Widget? playerNote;

  /// On the row with play / pause.
  final Key playButtonKey;

  const _LectureInfo({
    required this.playButtonKey,
    this.playerNote,
    required this.lecture,
    this.isFavorited,
    required this.isPlaying,
    required this.isLoading,
    required this.isCurrentLecture,
    required this.position,
    required this.duration,
    required this.speed,
    required this.onPlayPause,
    required this.onToggleFavorite,
    this.onStop,
    this.onSkipForward,
    this.onSkipBackward,
    this.onSeek,
    this.onSetSpeed,
    this.downloadButton,
    this.autoplayNext = false,
    this.onToggleAutoplay,
    this.isCompleted,
    this.onToggleCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(lecture.title, style: theme.textTheme.headlineSmall),
        if (lecture.subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            lecture.subtitle!,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 8),
        if (lecture.durationSeconds > 0)
          Text(
            formatLength(context.l10n, lecture.durationSeconds),
            style: theme.textTheme.bodySmall,
          ),
        const SizedBox(height: 24),
        Row(
          key: playButtonKey,
          children: [
            FilledButton.icon(
              key: TestKeys.playPause,
              onPressed: isLoading ? null : onPlayPause,
              icon: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(isPlaying ? Icons.pause : Icons.play_arrow),
              label: Text(isPlaying ? context.l10n.pause : context.l10n.play),
            ),
            const SizedBox(width: 12),
            IconButton.outlined(
              key: TestKeys.favoriteToggle,
              onPressed: isFavorited == null ? null : onToggleFavorite,
              icon: Icon(
                (isFavorited ?? false)
                    ? Icons.favorite
                    : Icons.favorite_outline,
                color: (isFavorited ?? false) ? theme.colorScheme.error : null,
              ),
            ),
            const SizedBox(width: 12),
            IconButton.outlined(
              onPressed: isCompleted == null ? null : onToggleCompleted,
              icon: Icon(
                (isCompleted ?? false)
                    ? Icons.check_circle
                    : Icons.check_circle_outline,
                color: (isCompleted ?? false)
                    ? theme.colorScheme.primary
                    : null,
              ),
              tooltip: isCompleted == null
                  ? context.l10n.loadingCompletion
                  : (isCompleted!
                        ? context.l10n.markIncomplete
                        : context.l10n.markComplete),
            ),
            if (downloadButton != null) ...[
              const SizedBox(width: 12),
              downloadButton!,
            ],
          ],
        ),
        // Full player controls shown when this lecture is loaded
        const SizedBox(height: 20),
        _FullPlayerControls(
          position: position ?? Duration.zero,
          duration: duration,
          speed: speed,
          onSeek: onSeek,
          onSkipBackward: onSkipBackward,
          onSkipForward: onSkipForward,
          onStop: onStop,
          onSetSpeed: onSetSpeed,
          autoplayNext: autoplayNext,
          onToggleAutoplay: onToggleAutoplay,
        ),
        ?playerNote,
        if (lecture.description != null) ...[
          const SizedBox(height: 24),
          Text(context.l10n.about, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Text(lecture.description!, style: theme.textTheme.bodyMedium),
        ],
      ],
    );
  }
}

class _FullPlayerControls extends StatelessWidget {
  final Duration position;
  final Duration duration;
  final double speed;
  final VoidCallback? onSkipBackward;
  final VoidCallback? onSkipForward;
  final VoidCallback? onStop;
  final ValueChanged<Duration>? onSeek;
  final ValueChanged<double>? onSetSpeed;
  final bool autoplayNext;
  final VoidCallback? onToggleAutoplay;

  const _FullPlayerControls({
    required this.position,
    required this.duration,
    required this.speed,
    this.onSkipBackward,
    this.onSkipForward,
    this.onStop,
    this.onSeek,
    this.onSetSpeed,
    this.autoplayNext = false,
    this.onToggleAutoplay,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Seek slider
        SeekSlider(
          position: position,
          duration: duration,
          onSeek: onSeek,
          theme: SliderTheme.of(context).copyWith(trackHeight: 4),
        ),
        // Position / duration labels
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            textDirection: TextDirection.ltr,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formatPosition(position), style: theme.textTheme.labelSmall),
              Text(formatPosition(duration), style: theme.textTheme.labelSmall),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Transport controls: one line on a phone, two where the text is large
        // or the screen very narrow.
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Time runs left to right in every language.
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    textDirection: TextDirection.ltr,
                    children: [
                      IconButton(
                        key: TestKeys.skipBackward,
                        icon: const Icon(Icons.replay_10),
                        onPressed: onSkipBackward,
                        tooltip: context.l10n.back10,
                      ),
                      IconButton(
                        key: TestKeys.skipForward,
                        icon: const Icon(Icons.forward_10),
                        onPressed: onSkipForward,
                        tooltip: context.l10n.forward10,
                      ),
                    ],
                  ),
                  SpeedMenu(
                    speed: speed,
                    onSetSpeed: onSetSpeed,
                    builder: (label) => Chip(label: Text(label)),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: _AutoplayToggle(
                      value: autoplayNext,
                      onToggle: onToggleAutoplay,
                    ),
                  ),
                  IconButton(
                    key: TestKeys.stopLecture,
                    onPressed: onStop,
                    icon: const Icon(Icons.stop),
                    color: theme.colorScheme.onSurfaceVariant,
                    tooltip: context.l10n.stop,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Whether the next class plays when this one ends. A named switch, since no
/// icon alone says this and a phone shows no tooltip. The whole of it is one
/// button.
class _AutoplayToggle extends StatelessWidget {
  final bool value;
  final VoidCallback? onToggle;

  const _AutoplayToggle({required this.value, this.onToggle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onToggle = this.onToggle;
    return MergeSemantics(
      child: InkWell(
        key: TestKeys.autoplayToggle,
        onTap: onToggle,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  context.l10n.autoplay,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              ExcludeFocus(
                child: Switch(
                  padding: EdgeInsets.zero,
                  value: value,
                  onChanged: onToggle == null ? null : (_) => onToggle(),
                  thumbIcon: const WidgetStateProperty.fromMap({
                    WidgetState.selected: Icon(Icons.play_arrow),
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResourcesPanel extends StatelessWidget {
  final Lecture lecture;
  final ValueChanged<Resource> onResourceTapped;

  const _ResourcesPanel({
    required this.lecture,
    required this.onResourceTapped,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(context.l10n.resources, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        ...lecture.resources.map(
          (r) => ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(r.title),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => onResourceTapped(r),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}

@Preview(name: 'LectureScreen - default')
Widget previewLectureScreenDefault() => LectureScreen(
  lecture: const Lecture(
    id: 'lec1',
    title: 'In the Beginning',
    subtitle: 'Creation and its meaning',
    description: 'A deep dive into the opening chapters of Genesis and what they teach us about the nature of existence.',
    durationSeconds: 2700,
  ),
  onPlayPause: () {},
  onToggleFavorite: () {},
  onResourceTapped: (_) {},
);

@Preview(name: 'LectureScreen - idle')
Widget previewLectureScreenIdle() => LectureScreen(
  lecture: const Lecture(
    id: 'lec1',
    title: 'In the Beginning',
    subtitle: 'Creation and its meaning',
    description: 'A deep dive into the opening chapters of Genesis and what they teach us about the nature of existence.',
    durationSeconds: 2700,
  ),
  isCurrentLecture: false,
  position: Duration.zero,
  onPlayPause: () {},
  onToggleFavorite: () {},
  onResourceTapped: (_) {},
);

@Preview(name: 'LectureScreen - playing with controls')
Widget previewLectureScreenPlaying() => LectureScreen(
  lecture: const Lecture(
    id: 'lec1',
    title: 'In the Beginning',
    subtitle: 'Creation and its meaning',
    description: 'A deep dive into the opening chapters of Genesis and what they teach us about the nature of existence.',
    durationSeconds: 2700,
  ),
  isPlaying: true,
  isCurrentLecture: true,
  position: const Duration(minutes: 12),
  duration: const Duration(minutes: 45),
  speed: 1.0,
  isFavorited: true,
  onPlayPause: () {},
  onToggleFavorite: () {},
  onResourceTapped: (_) {},
  onStop: () {},
  onSkipForward: () {},
  onSkipBackward: () {},
  onSeek: (_) {},
  onSetSpeed: (_) {},
);

@Preview(name: 'LectureScreen - loading')
Widget previewLectureScreenLoading() => LectureScreen(
  lecture: const Lecture(
    id: 'lec1',
    title: 'In the Beginning',
    subtitle: 'Creation and its meaning',
    durationSeconds: 2700,
  ),
  isLoading: true,
  onPlayPause: () {},
  onToggleFavorite: () {},
  onResourceTapped: (_) {},
);

@Preview(name: 'LectureScreen - with resources')
Widget previewLectureScreenWithResources() => LectureScreen(
  lecture: const Lecture(
    id: 'lec1',
    title: 'In the Beginning',
    subtitle: 'Creation and its meaning',
    durationSeconds: 2700,
    resources: [
      Resource(id: 'r1', title: 'Source Sheet — Genesis 1-3', url: ''),
      Resource(id: 'r2', title: 'Supplementary Reading', url: ''),
    ],
  ),
  onPlayPause: () {},
  onToggleFavorite: () {},
  onResourceTapped: (_) {},
);
