import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:ui/ui.dart';

import '../data/text_settings.dart';
import '../providers/text_playback.dart';
import '../providers/text_providers.dart';
import '../reader/chapter_text.dart';
import '../reader/class_sheet.dart';
import '../reader/reader_model.dart';
import '../reader/reader_providers.dart';
import '../reader/reader_toolbar.dart';
import '../router/text_routes.dart';

/// A chapter's text, the app's main screen: read it, tap a line to hear the
/// best class explain it, follow along as the class plays.
///
/// Opens at [lineId] (`?line=`) when given, scrolling there and briefly
/// marking it. The place read is saved (debounced) as
/// [TextSettings.lastRead].
///
/// The whole chapter is laid out at once (a Column in a scroll view, not a
/// lazy list): the largest chapter is ~150 lines, cheap to lay out, and
/// having every line built makes scrolling to any line exact
/// (`Scrollable.ensureVisible` on its key) and finding the topmost visible
/// line a plain walk, with no offset estimates.
class ChapterReaderPage extends ConsumerStatefulWidget {
  const ChapterReaderPage({super.key, required this.chapterKey, this.lineId});

  final String chapterKey;
  final String? lineId;

  @override
  ConsumerState<ChapterReaderPage> createState() => _ChapterReaderPageState();
}

class _ChapterReaderPageState extends ConsumerState<ChapterReaderPage> {
  static const _maxTextWidth = 760.0;
  static const _saveDelay = Duration(seconds: 1);
  static const _markFor = Duration(seconds: 3);

  final _scroll = ScrollController();
  final _viewportKey = GlobalKey();
  final _selectionKey = GlobalKey<SelectionAreaState>();
  final _lineKeys = <String, GlobalKey>{};
  final _current = ValueNotifier<Set<String>>(const {});
  final _marked = ValueNotifier<String?>(null);
  final _quiet = ScrollQuiet();
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  late final TextSettingsNotifier _settings;
  ProviderSubscription<Span?>? _spanSub;
  ProviderSubscription<bool>? _followSub;
  ProviderSubscription<String?>? _chosenLineSub;

  /// A class the reader just chose, to scroll to once where it stands is
  /// known ([readerChosenClassLineProvider]); cleared once done.
  String? _revealFor;

  /// Line ids in document order (for the topmost visible line).
  List<String> _order = const [];

  /// A line to open at once the text is laid out.
  String? _pendingLine;

  /// The line opened at, kept in place across reflows (fonts arriving)
  /// until the reader scrolls.
  String? _anchor;
  static const _anchorAlignment = 0.25;
  bool _hasSelection = false;
  int _programmatic = 0;
  Timer? _saveTimer;
  ReadingPlace? _unsaved;
  Timer? _markTimer;

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_onFontsChanged);
    _settings = ref.read(textSettingsProvider.notifier);
    _pendingLine = widget.lineId;
    _subscribe();
    _saveOpened();
  }

  @override
  void didUpdateWidget(ChapterReaderPage old) {
    super.didUpdateWidget(old);
    if (old.chapterKey != widget.chapterKey) {
      _spanSub?.close();
      _followSub?.close();
      _chosenLineSub?.close();
      _revealFor = null;
      _lineKeys.clear();
      _order = const [];
      _current.value = const {};
      _marked.value = null;
      _subscribe();
      _pendingLine = widget.lineId;
      if (_scroll.hasClients) _scroll.jumpTo(0);
      _saveOpened();
    } else if (widget.lineId != null && widget.lineId != old.lineId) {
      _pendingLine = widget.lineId;
    }
  }

  /// Opening a chapter records it as the place read, unless that would only
  /// blur a more precise place: opened without a line in the chapter the
  /// reader already left off in (the precise line there stays saved until
  /// the reader scrolls or plays).
  void _saveOpened() {
    final last = ref.read(textSettingsProvider).lastRead;
    if (widget.lineId == null && last?.chapterKey == widget.chapterKey) return;
    _queueSave(ReadingPlace(widget.chapterKey, widget.lineId));
  }

  void _subscribe() {
    _spanSub = ref.listenManual(
      readerCurrentSpanProvider(widget.chapterKey),
      (_, span) => _onSpan(span),
      fireImmediately: true,
    );
    _followSub = ref.listenManual(
      textSettingsProvider.select((s) => s.followAlong),
      (_, _) => _onSpan(ref.read(readerCurrentSpanProvider(widget.chapterKey))),
    );
    _chosenLineSub = ref.listenManual(
      readerChosenClassLineProvider(widget.chapterKey),
      (_, line) => _reveal(line),
    );
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_onFontsChanged);
    _spanSub?.close();
    _followSub?.close();
    _chosenLineSub?.close();
    _markTimer?.cancel();
    if (_saveTimer?.isActive ?? false) {
      _saveTimer!.cancel();
      final place = _unsaved;
      final settings = _settings;
      // Not during the tree's teardown: providers can't change then.
      if (place != null) {
        Future.microtask(() async {
          try {
            await settings.setLastRead(place);
          } on Object {
            // The app is shutting down (its providers are gone).
          }
        });
      }
    }
    _scroll.dispose();
    _current.dispose();
    _marked.dispose();
    super.dispose();
  }

  GlobalKey _keyFor(String lineId) =>
      _lineKeys.putIfAbsent(lineId, () => GlobalKey(debugLabel: lineId));

  // ── Follow along ──

  void _onSpan(Span? span) {
    final follow = ref.read(textSettingsProvider).followAlong;
    _current.value = follow && span != null ? span.keys.toSet() : const {};
    if (!follow || span == null || span.keys.isEmpty) return;
    if (!ref.read(playbackProvider).isPlaying) return;
    if (!_quiet.isQuiet(DateTime.now())) return;
    final first = span.keys.first;
    if (_visibility(first) == false) {
      _anchor = null;
      _scrollToLine(first, alignment: 0.5, animate: true);
    }
  }

  // ── Scrolling and measuring ──

  RenderBox? get _viewport =>
      _viewportKey.currentContext?.findRenderObject() as RenderBox?;

  /// The line's vertical extent relative to the viewport, or null when it
  /// is not laid out.
  ({double top, double bottom})? _extent(String lineId) {
    final vp = _viewport;
    final box = _lineKeys[lineId]?.currentContext?.findRenderObject();
    if (vp == null || box is! RenderBox || !box.attached || !vp.attached) {
      return null;
    }
    final top = box.localToGlobal(Offset.zero, ancestor: vp).dy;
    return (top: top, bottom: top + box.size.height);
  }

  /// Whether [lineId] is at least partly in view (null when unknown).
  bool? _visibility(String lineId) {
    final e = _extent(lineId);
    final vp = _viewport;
    if (e == null || vp == null) return null;
    return e.bottom > 0 && e.top < vp.size.height;
  }

  /// The first line whose bottom is below the viewport's top.
  String? _topmostLine() {
    for (final id in _order) {
      final e = _extent(id);
      if (e != null && e.bottom > 8) return id;
    }
    return null;
  }

  Future<void> _scrollToLine(
    String lineId, {
    required double alignment,
    bool animate = false,
  }) async {
    final context = _lineKeys[lineId]?.currentContext;
    if (context == null) return;
    _programmatic++;
    try {
      await Scrollable.ensureVisible(
        context,
        alignment: alignment,
        duration: animate ? const Duration(milliseconds: 450) : Duration.zero,
        curve: Curves.easeInOut,
      );
    } finally {
      _programmatic--;
    }
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    if (n is ScrollUpdateNotification &&
        (n.dragDetails != null || _programmatic == 0)) {
      _quiet.userScrolled(DateTime.now());
      _anchor = null;
    } else if (n is ScrollEndNotification) {
      final top = _topmostLine();
      if (top != null) _queueSave(ReadingPlace(widget.chapterKey, top));
    }
    return false;
  }

  void _openPending() {
    final id = _pendingLine;
    if (id == null || !mounted) return;
    if (!_order.contains(id)) {
      _pendingLine = null;
      return;
    }
    if (_lineKeys[id]?.currentContext == null) return;
    _pendingLine = null;
    _anchor = id;
    _scrollToLine(id, alignment: _anchorAlignment);
    _markTimer?.cancel();
    _marked.value = id;
    _markTimer = Timer(_markFor, () {
      if (mounted) _marked.value = null;
    });
    _queueSave(ReadingPlace(widget.chapterKey, id));
  }

  /// Keeps the reader's place when the text reflows: the anchor line (opened
  /// at) returns to its place, or else the topmost visible line stays where
  /// it is on screen (nothing moves while at the very top).
  void _keepPlace() {
    final anchor = _anchor;
    if (anchor != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToLine(anchor, alignment: _anchorAlignment);
      });
      return;
    }
    if (!_scroll.hasClients || _scroll.offset <= 0) return;
    final id = _topmostLine();
    final before = id == null ? null : _extent(id)?.top;
    if (id == null || before == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final after = _extent(id)?.top;
      if (!mounted || after == null || !_scroll.hasClients) return;
      final p = _scroll.position;
      _programmatic++;
      p.jumpTo(
        (p.pixels + after - before).clamp(p.minScrollExtent, p.maxScrollExtent),
      );
      _programmatic--;
    });
  }

  /// Fonts loaded late (web fetches Hebrew glyphs on demand) reflow the text.
  void _onFontsChanged() => _keepPlace();

  void _setFontScale(double scale) {
    _keepPlace();
    _settings.setFontScale(scale);
  }

  // ── Saving the place read ──

  void _queueSave(ReadingPlace place) {
    _unsaved = place;
    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDelay, () {
      if (_unsaved != null) _settings.setLastRead(_unsaved);
    });
  }

  // ── Playing ──

  Future<void> _play(String lineId) async {
    final index = ref.read(chapterFollowIndexProvider(widget.chapterKey)).value;
    if (index == null) return;
    _queueSave(ReadingPlace(widget.chapterKey, lineId));
    final playback = ref.read(textPlaybackProvider);
    final teacher = playback.teacherFor(index.data);
    final result = await playback.playLine(
      widget.chapterKey,
      index.data,
      lineId,
    );
    if (!mounted) return;
    // The intro offer, when there is one, is up in the player area by now
    // (fromStartOfferProvider); the note shows above the player, beside it.
    if (result == null) {
      _note('That class is not available right now.');
    } else if (result.fellBack) {
      final now = index.lecture(result.lectureId);
      _note(
        'Selected class has no lessons on this line; playing '
        '${now == null ? 'another teacher' : '${now.series}: ${now.title}'}.',
      );
    } else if (teacher.fellBack) {
      _note(
        'Your teacher has no classes on this chapter; playing '
        '${teacher.series?.title ?? 'another teacher'}.',
      );
    }
  }

  void _tapLine(String lineId) {
    if (_hasSelection) {
      // A tap on selected text dismisses the selection, it does not play.
      _selectionKey.currentState?.selectableRegion.clearSelection();
      _hasSelection = false;
      return;
    }
    _play(lineId);
  }

  /// The hint on lines marked as playing another teacher
  /// ([readerMarkedLinesProvider]).
  static const _markHint = 'Selected class has no lessons on this line';

  /// Shows [text] briefly at the foot of the reader, above the player area
  /// (the reader's own messenger), so it never covers the player or the
  /// intro offer under it.
  void _note(String text) {
    _messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 4)),
      );
  }

  /// The class list: choose a class, download classes.
  void _openClasses() {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (sheetContext) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
        ),
        child: _ClassSheetBinding(
          chapterKey: widget.chapterKey,
          onSelect: (lecture) {
            Navigator.of(sheetContext).pop();
            _chooseClass(lecture);
          },
        ),
      ),
    );
  }

  /// Chooses [lecture] and, with follow along on, scrolls the text to where
  /// it stands ([_reveal]).
  Future<void> _chooseClass(ChapterAlignmentsLecture lecture) async {
    _revealFor = lecture.id;
    final ok = await ref
        .read(textPlaybackProvider)
        .selectClass(widget.chapterKey, lecture.id);
    if (!mounted) return;
    if (!ok) {
      _revealFor = null;
      _note('That class is not available right now.');
      return;
    }
    // Already known (the class was loaded, or its place was read before it
    // finished loading): the listener won't hear a change.
    _reveal(ref.read(readerChosenClassLineProvider(widget.chapterKey)));
  }

  /// Scrolls to [line], where the class just chosen ([_revealFor]) stands,
  /// once it is that class's and known: an explicit choice, so it scrolls
  /// while paused and right after the reader scrolled, unlike the running
  /// follow-along. Only with follow along on, and once per choice.
  void _reveal(String? line) {
    final id = _revealFor;
    if (id == null || line == null) return;
    if (ref.read(playbackProvider).currentLecture?.id != id) return;
    _revealFor = null;
    if (!ref.read(textSettingsProvider).followAlong) return;
    if (_visibility(line) == true) return;
    _anchor = null;
    _scrollToLine(line, alignment: 0.5, animate: true);
  }

  /// Makes [series] the teacher. When another teacher's class is chosen,
  /// loads [series]' first class on this chapter (the site's rule), so the
  /// lines play the teacher just picked.
  Future<void> _chooseTeacher(ChapterSeries series) async {
    await _settings.setPreferredSeries(series.id);
    final index = ref.read(chapterFollowIndexProvider(widget.chapterKey)).value;
    if (index == null || !mounted) return;
    final selected = ref.read(textPlaybackProvider).selectedClass(index.data);
    if (selected == null ||
        index.data.lectures[selected].seriesId == series.id) {
      return;
    }
    final first = index.data.lectures
        .where((l) => l.seriesId == series.id)
        .firstOrNull;
    if (first != null) await _chooseClass(first);
  }

  // ── Build ──

  @override
  Widget build(BuildContext context) {
    final key = widget.chapterKey;
    final sections = ref.watch(readerSectionsProvider(key));
    final index = ref.watch(chapterFollowIndexProvider(key)).value;
    final fontScale = ref.watch(
      textSettingsProvider.select((s) => s.fontScale),
    );
    final follow = ref.watch(textSettingsProvider.select((s) => s.followAlong));
    final (:teacher, :chosen, :classes) = _watchClassChoice(
      ref,
      key,
    );
    final chosenDownloaded = ref.watch(
      downloadIndexProvider.select(
        (i) => chosen != null && (i[chosen.id]?.isFinished ?? false),
      ),
    );
    final theme = Theme.of(context);

    // Its own messenger and scaffold, so the reader's notes show at the foot
    // of the text, not over the shell's player area.
    return ScaffoldMessenger(
      key: _messenger,
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: Column(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxTextWidth + 32),
                child: ReaderToolbar(
                  series: index?.data.series ?? const [],
                  teacher: teacher,
                  onTeacher: _chooseTeacher,
                  classes: classes,
                  selectedClass: chosen,
                  selectedDownloaded: chosenDownloaded,
                  onOpenClasses: _openClasses,
                  followAlong: follow,
                  onFollowAlong: _settings.setFollowAlong,
                  fontScale: fontScale,
                  onFontScale: _setFontScale,
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: sections.when(
                loading: () => const ContentLoadingIndicator(),
                error: (e, _) => ContentErrorWidget(
                  error: e,
                  onRetry: () => ref.invalidate(chapterProvider(key)),
                ),
                data: (sections) =>
                    _text(context, sections, index, fontScale, follow),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _text(
    BuildContext context,
    List<ReaderSection> sections,
    ChapterFollowIndex? index,
    double fontScale,
    bool follow,
  ) {
    _order = [
      for (final s in sections)
        for (final l in s.lines) l.id,
    ];
    if (_pendingLine != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
    }
    final keys = ref.watch(chapterKeysProvider).value;
    final at = keys?.indexOf(widget.chapterKey) ?? -1;
    final theme = Theme.of(context);
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: Scrollbar(
        controller: _scroll,
        child: SingleChildScrollView(
          key: _viewportKey,
          controller: _scroll,
          padding: const EdgeInsets.only(top: 8, bottom: 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxTextWidth),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      at >= 0 ? 'Chapter ${at + 1}' : widget.chapterKey,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    SelectionArea(
                      key: _selectionKey,
                      onSelectionChanged: (c) =>
                          _hasSelection = c != null && c.plainText.isNotEmpty,
                      child: ChapterText(
                        sections: sections,
                        lineKey: _keyFor,
                        current: _current,
                        marked: _marked,
                        fontScale: fontScale,
                        playableLines: index?.playableLines ?? const {},
                        markedLines: ref.watch(
                          readerMarkedLinesProvider(widget.chapterKey),
                        ),
                        markHint: _markHint,
                        onPlayLine: index == null ? null : _play,
                        onTapLine: index != null && follow ? _tapLine : null,
                      ),
                    ),
                    if (keys != null && at >= 0)
                      _ChapterNav(
                        previous: at > 0 ? keys[at - 1] : null,
                        previousLabel: 'Chapter $at',
                        next: at + 1 < keys.length ? keys[at + 1] : null,
                        nextLabel: 'Chapter ${at + 2}',
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The reader's teacher, chosen class and the classes its class picker
/// offers: the teacher's on this chapter, plus the chosen one when it is
/// another teacher's (played from elsewhere).
({
  ChapterSeries? teacher,
  ChapterAlignmentsLecture? chosen,
  List<ChapterAlignmentsLecture> classes,
})
_watchClassChoice(WidgetRef ref, String key) {
  final index = ref.watch(chapterFollowIndexProvider(key)).value;
  final teacher = ref.watch(readerTeacherProvider(key));
  final selected = ref.watch(readerSelectedClassProvider(key));
  final chosen = index == null || selected == null
      ? null
      : index.data.lectures[selected];
  final classes = index == null
      ? const <ChapterAlignmentsLecture>[]
      : [
          for (final l in index.data.lectures)
            if (l.seriesId == teacher?.id || l.id == chosen?.id) l,
        ];
  return (
    teacher: teacher,
    chosen: chosen,
    classes: classes,
  );
}

/// [ClassSheet] bound to the reader's choice and the downloads: each class
/// has its download button, and with two or more classes by the teacher on
/// the chapter, a bar downloads them all.
class _ClassSheetBinding extends ConsumerWidget {
  const _ClassSheetBinding({required this.chapterKey, required this.onSelect});

  final String chapterKey;
  final ValueChanged<ChapterAlignmentsLecture> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:teacher, :chosen, :classes) = _watchClassChoice(
      ref,
      chapterKey,
    );
    final downloads = ref.watch(downloadsSupportedProvider);
    final mine = [
      for (final c in classes)
        if (c.seriesId == teacher?.id) c,
    ];
    final content = ref.read(contentDataSourceProvider);
    return ClassSheet(
      classes: classes,
      selectedId: chosen?.id,
      onSelect: onSelect,
      title: teacher?.title,
      header: downloads && teacher != null && mine.length >= 2
          ? GroupDownloadBar(
              title: 'All ${mine.length} classes on this chapter',
              items: [
                for (final c in mine)
                  (id: c.id, durationSeconds: c.durationSeconds ?? 0),
              ],
              lectureFor: content.getLecture,
              // The sheet stays open; the bar shows the progress.
              announce: false,
            )
          : null,
      trailingFor: (c) =>
          LectureDownloadButton(lectureId: c.id, title: c.title),
    );
  }
}

/// Previous / next chapter links at the end of the text.
class _ChapterNav extends StatelessWidget {
  const _ChapterNav({
    this.previous,
    required this.previousLabel,
    this.next,
    required this.nextLabel,
  });

  final String? previous;
  final String previousLabel;
  final String? next;
  final String nextLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Row(
        children: [
          if (previous != null)
            TextButton.icon(
              onPressed: () => context.go(TextRoutes.chapter(previous!)),
              icon: const Icon(Icons.chevron_left),
              label: Text(previousLabel),
            ),
          const Spacer(),
          if (next != null)
            TextButton.icon(
              onPressed: () => context.go(TextRoutes.chapter(next!)),
              icon: const Icon(Icons.chevron_right),
              label: Text(nextLabel),
              iconAlignment: IconAlignment.end,
            ),
        ],
      ),
    );
  }
}
