import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:ui/ui.dart';

import '../data/line_words.dart';
import '../data/text_settings.dart';
import '../plugin/plugin_providers.dart';
import '../plugin/text_extension.dart';
import '../providers/from_start_offer.dart';
import '../providers/text_playback.dart';
import '../providers/text_providers.dart';
import '../reader/class_sheet.dart';
import '../reader/line_scroller.dart';
import '../reader/line_view.dart';
import '../reader/reader_model.dart';
import '../reader/reader_providers.dart';
import '../reader/reader_toolbar.dart';
import '../reader/reader_colors.dart';
import '../reader/reading_options.dart';
import '../reader/reading_place_saver.dart';
import '../reader/shiur.dart';
import '../reader/shiur_sheet.dart';
import '../providers/recent_providers.dart';
import '../router/text_routes.dart';
import '../text/fonts.dart';

/// A chapter's text, the app's main screen: read it, tap a line to hear the
/// best class explain it, follow along as the class plays. The app's
/// [TextLayout] arranges the text; the page owns the lines (the core's
/// [ReaderLineView]), the scrolling and the playing.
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

/// What follow-along is on: the lines, and the words of them last read.
typedef _Followed = ({Set<String> lines, LineWords? words});

class _ChapterReaderPageState extends ConsumerState<ChapterReaderPage> {
  static const _markFor = Duration(seconds: 3);

  final _scroller = LineScroller();
  final _selectionKey = GlobalKey<SelectionAreaState>();
  final _current = ValueNotifier<Set<String>>(const {});
  final _words = ValueNotifier<LineWords?>(null);
  final _plays = ValueNotifier<int>(0);
  final _taps = ValueNotifier<LineTap?>(null);

  /// Follow along held by a plugin ([ReaderScope.pauseFollow]).
  final _followPaused = ValueNotifier<bool>(false);
  final _marked = ValueNotifier<String?>(null);
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  /// The text's scroll view, kept mounted however the plugins wrap it.
  final _textPaneKey = GlobalKey(debugLabel: 'text pane');

  late final TextSettingsNotifier _settings;
  late final ReadingPlaceSaver _place;
  late final ProviderSubscription<Span?> _spanSub;
  late final ProviderSubscription<LineWords?> _wordsSub;
  late final ProviderSubscription<String?> _chosenLineSub;
  late final ProviderSubscription<AsyncValue<ChapterFollowIndex?>> _teacherSub;
  late final ProviderSubscription<bool> _underWaySub;

  /// A class the reader just chose, to scroll to once where it stands is
  /// known ([readerChosenClassLineProvider]). Cleared once done, and by
  /// anything that loads another class meanwhile (a line tapped).
  String? _revealFor;

  /// A line to open at once the text is laid out.
  String? _pendingLine;

  bool _hasSelection = false;
  Timer? _markTimer;

  /// Follow-along waiting out the quiet window ([_follow]).
  Timer? _followTimer;

  /// What was followed (lines, and words of them where the data has them)
  /// when the text was last placed: by follow-along showing it, or by the
  /// reader scrolling while it was current. While it stays current, [_follow]
  /// leaves the reader anywhere the class may be ([_isWithClass]). Null when the next follow is to show the line itself.
  _Followed? _placedFor;

  /// Whether the text has been laid out once (follow-along catches up then).
  bool _laidOut = false;

  /// The page's actions, for the plugins' bodies and the extensions'
  /// options.
  late final ReaderScope _scope = ReaderScope(
    chapterKey: widget.chapterKey,
    openedAt: widget.lineId,
    current: _current,
    plays: _plays,
    taps: _taps,
    view: _scroller.view,
    followPaused: _followPaused,
    reflow: (change) {
      _scroller.keepPlace();
      return change();
    },
    revealLine: _revealLine,
    alignLine: _alignLine,
    pauseFollow: _pauseFollow,
    resumeFollow: _resumeFollow,
    playLine: _play,
    playAt: _playAt,
    note: _note,
  );

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_onFontsChanged);
    _settings = ref.read(textSettingsProvider.notifier);
    _place = ReadingPlaceSaver(_settings);
    _pendingLine = widget.lineId;
    _spanSub = ref.listenManual(
      readerFollowedSpanProvider(widget.chapterKey),
      (_, span) => _onSpan(span),
      fireImmediately: true,
    );
    _wordsSub = ref.listenManual(
      readerFollowedWordsProvider(widget.chapterKey),
      (_, words) {
        _words.value = words;
        _follow();
      },
      fireImmediately: true,
    );
    // The span seldom changes just as a load ends or play starts: catch up
    // then, or follow-along would wait for the next line.
    _underWaySub = ref.listenManual(
      playbackProvider.select((s) => s.isPlaying && !s.isLoading),
      (_, underWay) {
        if (underWay) _follow();
      },
    );
    _chosenLineSub = ref.listenManual(
      readerChosenClassLineProvider(widget.chapterKey),
      (_, line) => _reveal(line),
    );
    // A teacher saved before series had teachers learns it here.
    _teacherSub = ref.listenManual(
      chapterFollowIndexProvider(widget.chapterKey),
      (_, index) {
        final series = index.value?.data.series;
        if (series != null) unawaited(_settings.learnTeacher(series));
      },
      fireImmediately: true,
    );
    _saveOpened();
  }

  /// A new chapter is a new page (the route keys it by chapter); only a new
  /// `?line=` within it arrives here.
  @override
  void didUpdateWidget(ChapterReaderPage old) {
    super.didUpdateWidget(old);
    assert(old.chapterKey == widget.chapterKey);
    if (widget.lineId != null && widget.lineId != old.lineId) {
      _pendingLine = widget.lineId;
    }
  }

  /// Opening a chapter records it as the place read. Opened without a line,
  /// it keeps the one the reader left off at there, if any, until they
  /// scroll or play.
  void _saveOpened() {
    final before = ref
        .read(recentlyReadProvider)
        .where((r) => r.place.chapterKey == widget.chapterKey)
        .firstOrNull;
    _place.queue(
      ReadingPlace(widget.chapterKey, widget.lineId ?? before?.place.lineId),
    );
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_onFontsChanged);
    _spanSub.close();
    _wordsSub.close();
    _chosenLineSub.close();
    _teacherSub.close();
    _underWaySub.close();
    _markTimer?.cancel();
    _followTimer?.cancel();
    _place.dispose();
    _scroller.dispose();
    _current.dispose();
    _words.dispose();
    _plays.dispose();
    _taps.dispose();
    _followPaused.dispose();
    _marked.dispose();
    super.dispose();
  }

  // ── Follow along ──

  /// Highlights the followed [span] and brings it into view ([_follow]).
  void _onSpan(Span? span) {
    _current.value = span?.keys.toSet() ?? const {};
    if (span == null) _placedFor = null;
    _follow();
  }

  /// While the class plays, brings the followed line into view, whichever
  /// way the class was started (a line here, the class picker, the Classes
  /// tab, a restored session). Not while the class is still loading (its
  /// position isn't its own yet) or a class just chosen is about to be
  /// revealed.
  ///
  /// A line is brought into view when it becomes current. After that only
  /// its start is known, not where past it the class is, so a reader who
  /// scrolls on is left alone while any line the class may be on is in view
  /// ([followRange]). Scrolled away from all of them, follow-along waits out
  /// the quiet window, then catches up, rather than waiting for the next
  /// line (which can be minutes of explanation away). Before the text is
  /// laid out, the first layout catches up. Not while a plugin holds it
  /// ([_followPaused]).
  void _follow() {
    _followTimer?.cancel();
    _followTimer = null;
    if (!mounted || _revealFor != null || _followPaused.value) return;
    final span = ref.read(readerFollowedSpanProvider(widget.chapterKey));
    if (span == null || span.keys.isEmpty) return;
    final playback = ref.read(playbackProvider);
    if (!playback.isPlaying || playback.isLoading) return;
    final wait = _scroller.quietLeft;
    if (wait > Duration.zero) {
      _followTimer = Timer(wait, _follow);
      return;
    }
    if (!_scroller.isLaidOut(span.keys.first)) return;
    final line = span.keys.first;
    final before = _placedFor;
    final now = _followed!;
    final words = now.words;
    final sameLine = before != null && setEquals(before.lines, now.lines);
    _placedFor = now;
    // The reader is with the class: caught up where they are.
    final shown = sameLine && before.words == words
        ? _isWithClass(span, words)
        // On to other words of the line, or to a line too tall to be shown
        // whole: the words are what to show.
        : words != null && (sameLine || _scroller.isTall(line))
        ? _scroller.areVisible(words) ?? false
        : false;
    if (!shown) {
      if (words != null && _scroller.isTall(line)) {
        _scroller.bringWords(words);
        return;
      }
      if (_scroller.bringIntoView(line, cause: ReaderScrollCause.follow)) {
        return;
      }
    }
    // Already in view: follow along has caught up all the same.
    _scroller.publish(ReaderScrollCause.follow);
  }

  /// What is followed now; null for nothing.
  _Followed? get _followed => _current.value.isEmpty
      ? null
      : (
          lines: _current.value,
          words: ref.read(readerFollowedWordsProvider(widget.chapterKey)),
        );

  /// Whether the text shows somewhere the class may be: from the [words] last
  /// read through the next ones, or without words, [_rangeOf] the lines.
  bool _isWithClass(Span span, LineWords? words) {
    if (words != null) {
      final all = ref.read(readerClassWordsProvider(widget.chapterKey));
      final next = all.indexOf(words) + 1;
      final between = _scroller.betweenInView(
        words,
        next < all.length ? all[next] : null,
      );
      if (between != null) return between;
    }
    return _scroller.anyInView(_rangeOf(span));
  }

  /// The lines the class in the player may be on during [span].
  List<String> _rangeOf(Span span) {
    final index = ref.read(chapterFollowIndexProvider(widget.chapterKey)).value;
    final spans = index?.spansFor(
      ref.read(playbackProvider).currentLecture?.id,
    );
    return followRange(_scroller.order, spans ?? const [], span);
  }

  /// A plugin holds follow along ([ReaderScope.pauseFollow]).
  void _pauseFollow() {
    if (!mounted) return;
    _followTimer?.cancel();
    _followTimer = null;
    _followPaused.value = true;
  }

  /// A plugin lets follow along go on ([ReaderScope.resumeFollow]).
  void _resumeFollow() {
    if (!mounted || !_followPaused.value) return;
    _followPaused.value = false;
    _follow();
  }

  /// Any play the reader asks for lets go of a plugin's hold (the play's
  /// own reveal and follow-along then apply), and shows the line it plays.
  void _releaseFollow() {
    _followPaused.value = false;
    _placedFor = null;
  }

  // ── Opening at a line, keeping the place ──

  void _openPending() {
    final id = _pendingLine;
    if (id == null || !mounted) return;
    if (!_scroller.order.contains(id)) {
      _pendingLine = null;
      return;
    }
    if (!_scroller.isLaidOut(id)) return;
    _pendingLine = null;
    _scroller.openAt(id);
    // Opened at a line the reader asked for: follow-along waits as after a
    // scroll by hand before it moves away to the playing line.
    final followed = ref.read(readerFollowedSpanProvider(widget.chapterKey));
    if (followed != null && !followed.keys.contains(id)) {
      _placedFor = _followed;
      _scroller.quiet.userScrolled(clock.now());
    }
    // Schedules the catch-up once that window ends: nothing else may (the
    // open's own scroll came before the window, and the span may not
    // change for minutes).
    _follow();
    _mark(id);
    _place.queue(ReadingPlace(widget.chapterKey, id));
  }

  /// Marks [lineId] briefly (a line opened at or revealed).
  void _mark(String lineId) {
    _markTimer?.cancel();
    _marked.value = lineId;
    _markTimer = Timer(_markFor, () {
      if (mounted) _marked.value = null;
    });
  }

  /// A plugin aligning the text to its pane ([ReaderScope.alignLine]): no
  /// mark, and the quiet window left as it is.
  void _alignLine(
    String lineId, {
    double alignment = LineScroller.anchorAlignment,
    bool animate = true,
  }) {
    if (!mounted ||
        !_scroller.order.contains(lineId) ||
        !_scroller.isLaidOut(lineId)) {
      return;
    }
    _scroller.alignLine(lineId, alignment: alignment, animate: animate);
  }

  /// A plugin's explicit reveal ([ReaderScope.revealLine]): scrolls to
  /// [lineId] whatever the quiet window, marks it, and has follow-along
  /// wait as after a scroll by hand when the line is not the followed one.
  void _revealLine(String lineId) {
    if (!mounted || !_scroller.order.contains(lineId)) return;
    _scroller.bringIntoView(lineId);
    final followed = ref.read(readerFollowedSpanProvider(widget.chapterKey));
    if (followed != null && !followed.keys.contains(lineId)) {
      _placedFor = _followed;
      _scroller.quiet.userScrolled(clock.now());
      _follow();
    }
    _mark(lineId);
  }

  /// Fonts loaded late (web fetches Hebrew glyphs on demand) reflow the text.
  void _onFontsChanged() => _scroller.keepPlace();

  void _setFontScale(double scale) {
    _scroller.keepPlace();
    _settings.setFontScale(scale);
  }

  bool _onScroll(ScrollNotification n) {
    final handled = _scroller.onScroll(
      n,
      onSettled: (top) => _place.queue(ReadingPlace(widget.chapterKey, top)),
    );
    if (n is ScrollUpdateNotification &&
        n.depth == 0 &&
        _scroller.lastCause == ReaderScrollCause.user &&
        _current.value.isNotEmpty) {
      _placedFor = _followed;
    }
    // The reader scrolled the followed line back into view: a plugin's
    // hold is over.
    if (n is ScrollEndNotification &&
        n.depth == 0 &&
        _followPaused.value &&
        _scroller.lastCause == ReaderScrollCause.user) {
      final span = ref.read(readerFollowedSpanProvider(widget.chapterKey));
      final line = span?.keys.firstOrNull;
      if (line != null && _scroller.isVisible(line) == true) {
        _followPaused.value = false;
      }
    }
    // A scroll by hand: follow-along comes back once the quiet window ends.
    if (!_scroller.isQuiet) _follow();
    return handled;
  }

  // ── Playing ──

  Future<void> _play(String lineId) async {
    final index = ref.read(chapterFollowIndexProvider(widget.chapterKey)).value;
    if (index == null) return;
    // A tap is the reader's latest choice: a class chosen before it is not
    // revealed any more.
    _revealFor = null;
    _releaseFollow();
    _plays.value++;
    _place.queue(ReadingPlace(widget.chapterKey, lineId));
    final result = await ref
        .read(textPlaybackProvider)
        .playLine(widget.chapterKey, index.data, lineId);
    if (!mounted) return;
    // The intro offer, when there is one, is up in the player area by now
    // (fromStartOfferProvider); the note shows above the player, beside it.
    if (result == null) {
      _note(context.l10n.classUnavailable);
      return;
    }
    final now = index.lecture(result.lectureId);
    final words = ref.read(seriesWordingProvider);
    switch (result.note) {
      case LinePlayNote.none:
        break;
      case LinePlayNote.otherTeacher:
        _note(
          context.l10n.playingInstead(
            words.noneOnLine,
            isolated(
              now == null ? words.another : '${now.series}: ${now.title}',
            ),
          ),
        );
      case LinePlayNote.teacherNotOnChapter:
        _note(
          context.l10n.playingInstead(
            words.noneOnChapter,
            isolated(now?.series ?? words.another),
          ),
        );
    }
  }

  /// A plugin's play ([ReaderScope.playAt]): [lectureId] from [at], an
  /// explicit choice, so the text shows where the class is then; with
  /// [first], the intro rule of a class's first line
  /// ([TextPlayback.playFirstAt]).
  Future<bool> _playAt(
    String lectureId,
    Duration at, {
    bool first = false,
  }) async {
    // The reader's latest choice: a class chosen before it is not revealed.
    _revealFor = null;
    _releaseFollow();
    _plays.value++;
    ref.read(fromStartOfferProvider.notifier).clear();
    final index = ref.read(chapterFollowIndexProvider(widget.chapterKey)).value;
    final playback = ref.read(textPlaybackProvider);
    final ok = first && index != null
        ? await playback.playFirstAt(
            widget.chapterKey,
            index.data,
            lectureId,
            at,
          )
        : await playback.playLecture(widget.chapterKey, lectureId, at);
    if (!mounted) return ok;
    if (!ok) {
      _note(context.l10n.classUnavailable);
      return false;
    }
    final data = ref.read(chapterFollowIndexProvider(widget.chapterKey)).value;
    final lecture = data?.data.lectureIndex(lectureId);
    final line = data == null || lecture == null
        ? null
        : classLineAt(data.data, lecture, at);
    if (line != null) {
      _place.queue(ReadingPlace(widget.chapterKey, line));
      if (ref.read(textSettingsProvider).followAlong) {
        _scroller.bringIntoView(line);
      }
    }
    return true;
  }

  void _tapLine(String lineId) {
    if (_hasSelection) {
      // A tap on selected text dismisses the selection, nothing more.
      _selectionKey.currentState?.selectableRegion.clearSelection();
      _hasSelection = false;
      return;
    }
    // Only the play button plays; a tap on the words points at the line
    // for the plugins (a study guide shows its place).
    _taps.value = LineTap(lineId);
  }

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

  // ── Choosing ──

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
    _releaseFollow();
    _plays.value++;
    final ok = await ref
        .read(textPlaybackProvider)
        .selectClass(widget.chapterKey, lecture.id);
    if (!mounted || _revealFor != lecture.id) return;
    if (!ok) {
      _revealFor = null;
      _note(context.l10n.classUnavailable);
      return;
    }
    if (ref.read(playbackProvider).currentLecture?.id != lecture.id) {
      // Something else was loaded meanwhile; that choice stands.
      _revealFor = null;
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
    // The provider can still hold the previous class's line until the
    // chosen one is the player's.
    if (ref.read(playbackProvider).currentLecture?.id != id) return;
    _revealFor = null;
    if (!ref.read(textSettingsProvider).followAlong) return;
    _scroller.bringIntoView(line);
  }

  /// The list of the shiurim on this chapter.
  void _openShiurim() {
    final index = ref.read(chapterFollowIndexProvider(widget.chapterKey)).value;
    if (index == null) return;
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
        child: ShiurSheet(
          shiurim: shiurimOn(index.data),
          labelOf: ref.read(seriesLabelProvider),
          title: ref.read(seriesWordingProvider).name,
          selectedId: ref.read(readerTeacherProvider(widget.chapterKey))?.id,
          onSelect: (series) {
            Navigator.of(sheetContext).pop();
            unawaited(_chooseShiur(series));
          },
        ),
      ),
    );
  }

  /// Makes [series] the reader's shiur. It starts nothing by itself, but
  /// takes the place of another shiur in the player: of one that plays, at
  /// the line it is on when [series] reads it too.
  Future<void> _chooseShiur(ChapterSeries series) async {
    final key = widget.chapterKey;
    final span = ref.read(readerCurrentSpanProvider(key));
    await _settings.setPreferredSeries(series.id, teacher: series.teacher);
    final index = ref.read(chapterFollowIndexProvider(key)).value;
    if (index == null || !mounted) return;
    final data = index.data;
    final first = classOnTeacherPick(
      data,
      ref.read(readerSelectedClassProvider(key)),
      series.id,
    );
    if (first == null) return;
    if (span != null && ref.read(playbackProvider).isPlaying) {
      for (final line in data.lines) {
        if (!span.keys.contains(line.lineId)) continue;
        for (final r in line.refs) {
          final lecture = data.lectures[r.lecture];
          if (lecture.seriesId != series.id) continue;
          await _playAt(lecture.id, durationOfSeconds(r.startSeconds));
          return;
        }
      }
    }
    await _chooseClass(
      await ref
              .read(textPlaybackProvider)
              .partToGoOnWith(key, data, series.id) ??
          first,
    );
  }

  /// The toolbar's Start or Continue.
  void _start(ShiurStart start) => unawaited(_playAt(start.part.id, start.at));

  // ── Build ──

  @override
  Widget build(BuildContext context) {
    final key = widget.chapterKey;
    final chapter = ref.watch(chapterProvider(key));
    final index = ref.watch(chapterFollowIndexProvider(key)).value;
    final fontScale = ref.watch(
      textSettingsProvider.select((s) => s.fontScale),
    );
    final follow = ref.watch(textSettingsProvider.select((s) => s.followAlong));
    final (:teacher, :chosen, classes: _, :own) = ref.watch(
      readerClassChoiceProvider(key),
    );
    final start = ref.watch(readerShiurStartProvider(key));
    final chosenDownloaded = ref.watch(
      downloadIndexProvider.select(
        (i) => chosen != null && (i[chosen.id]?.isFinished ?? false),
      ),
    );
    final theme = Theme.of(context);
    final maxTextWidth = ref.watch(
      textLayoutProvider.select((l) => l.maxTextWidth),
    );

    // Its own messenger and scaffold, so the reader's notes show at the foot
    // of the text, not over the shell's player area.
    return ScaffoldMessenger(
      key: _messenger,
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: Column(
          children: [
            _toolbarBackground(
              context,
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: switch (maxTextWidth) {
                      final w? => w + 32,
                      null => double.infinity,
                    },
                  ),
                  child: ReaderToolbar(
                    series: index?.data.series ?? const [],
                    shiur: teacher,
                    chooseLabel: ref.watch(
                      seriesWordingProvider.select((w) => w.name),
                    ),
                    onOpenShiurim: _openShiurim,
                    start: start,
                    onStart: start == null ? null : () => _start(start),
                    parts: own,
                    selectedPart: chosen,
                    selectedDownloaded: chosenDownloaded,
                    onOpenParts: _openClasses,
                    followAlong: follow,
                    // Off while there is nothing to follow: the class in the
                    // player, or every one here, is without line times.
                    onFollowAlong:
                        index != null &&
                            (chosen == null
                                ? index.followed.isNotEmpty
                                : index.followed.contains(chosen.id))
                        ? _settings.setFollowAlong
                        : null,
                    readingOptions: (_) => _ReadingOptionsBinding(
                      scope: _scope,
                      onFontScale: _setFontScale,
                    ),
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: chapter.when(
                loading: () => const ContentLoadingIndicator(),
                error: (e, _) => ContentErrorWidget(
                  error: e,
                  onRetry: () => ref.invalidate(chapterProvider(key)),
                ),
                data: (chapter) =>
                    _body(context, _text(context, chapter, index, fontScale)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The text's scroll view as the app's plugins wrap it (a companion pane
  /// beside it, say), in their order.
  Widget _body(BuildContext context, Widget text) {
    Widget body = KeyedSubtree(
      key: _textPaneKey,
      // Its pane resized: what is in view is published again.
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: _scroller.onMetrics,
        child: text,
      ),
    );
    for (final plugin in ref.watch(readerPluginsProvider)) {
      body = plugin.wrapBody(context, _scope, body);
    }
    return body;
  }

  Widget _text(
    BuildContext context,
    Chapter chapter,
    ChapterFollowIndex? index,
    double fontScale,
  ) {
    _scroller.order = [
      for (final g in chapterParagraphs(chapter))
        for (final l in g.lines) l.id,
    ];
    if (_pendingLine != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
    }
    if (!_laidOut) {
      _laidOut = true;
      // After any line opened at: follow-along catches up once laid out.
      WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
    }
    final keys = ref.watch(siblingChapterKeysProvider(widget.chapterKey)).value;
    final at = keys?.indexOf(widget.chapterKey) ?? -1;
    final name = ref.watch(chapterNameProvider);
    _ChapterLink link(int i) => (
      name: name(keys![i], i),
      open: () => context.go(TextRoutes.chapter(keys[i])),
    );
    final marked = ref.watch(readerMarkedLinesProvider(widget.chapterKey));
    final markHint = ref.watch(
      seriesWordingProvider.select((w) => w.noneOnLine),
    );
    final layout = ref.watch(textLayoutProvider);
    final theme = Theme.of(context);
    final textStyle = hebrewStyle(
      (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(
        fontSize: ReaderTextScope.baseFontSize * fontScale,
        height: 1.75,
        color: theme.colorScheme.onSurface,
      ),
    );
    final playable = index?.playableLines ?? const <String>{};
    final starts = ref.watch(readerClassStartsProvider(widget.chapterKey));
    final hasWords =
        ref.watch(chapterWordsProvider(widget.chapterKey)).value?.isNotEmpty ??
        false;
    // The core's line: the layout places it, the page scrolls to it,
    // highlights it and plays from it.
    Widget line(ReaderLine line, {TextStyle? style}) {
      final plays = index != null && playable.contains(line.id);
      final start = plays ? starts[line.id] : null;
      return ReaderLineView(
        key: _scroller.keyFor(line.id),
        line: line,
        style: style ?? textStyle,
        current: _current,
        marked: _marked,
        words: hasWords ? _words : null,
        markHint: marked.contains(line.id) ? markHint : null,
        onPlay: plays ? () => _play(line.id) : null,
        onTap: () => _tapLine(line.id),
        classStart: start == null
            ? null
            : LineClassStart(
                label: classStartLabel(context.l10n, start),
                onPlay: () => _playAt(start.lectureId, start.start),
              ),
      );
    }

    final scope = ReaderTextScope(
      chapterKey: widget.chapterKey,
      chapter: chapter,
      fontScale: fontScale,
      textStyle: textStyle,
      line: line,
    );
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: Scrollbar(
        controller: _scroller.controller,
        child: SingleChildScrollView(
          key: _scroller.viewportKey,
          controller: _scroller.controller,
          padding: const EdgeInsets.only(top: 8, bottom: 32),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: layout.maxTextWidth ?? double.infinity,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      at >= 0 ? name(widget.chapterKey, at) : widget.chapterKey,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    SelectionArea(
                      key: _selectionKey,
                      onSelectionChanged: (c) =>
                          _hasSelection = c != null && c.plainText.isNotEmpty,
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: Builder(
                          builder: (context) =>
                              layout.buildText(context, scope),
                        ),
                      ),
                    ),
                    for (final plugin in ref.watch(readerPluginsProvider))
                      ?plugin.chapterFoot(context, _scope),
                    if (keys != null && at >= 0)
                      _ChapterNav(
                        previous: at > 0 ? link(at - 1) : null,
                        next: at + 1 < keys.length ? link(at + 1) : null,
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

/// The toolbar on its theme's band colour, when the theme has one (paper).
/// Always the same widget shape, so a change of look never rebuilds the
/// toolbar (that would close its open reading options).
Widget _toolbarBackground(BuildContext context, Widget toolbar) => ColoredBox(
  color: ReaderColors.of(context).toolbar ?? Colors.transparent,
  child: toolbar,
);

/// [ReadingOptions] bound to the text size and the app's look, with the
/// layout's rows after them, then each plugin's. It watches them itself so
/// the sheet (its own route) updates as they change; the size goes through
/// the page's callback, which keeps the reading place (the rows use
/// [scope]'s reflow).
class _ReadingOptionsBinding extends ConsumerWidget {
  const _ReadingOptionsBinding({
    required this.scope,
    required this.onFontScale,
  });

  final ReaderScope scope;
  final ValueChanged<double> onFontScale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final options = [
      ...ref.watch(textLayoutProvider).readingOptions,
      for (final p in ref.watch(readerPluginsProvider)) ...p.readingOptions,
    ];
    return ReadingOptions(
      fontScale: ref.watch(textSettingsProvider.select((s) => s.fontScale)),
      onFontScale: onFontScale,
      appearance: ref.watch(appearanceModeProvider),
      onAppearance: ref.read(appSettingsProvider.notifier).setAppearance,
      extra: [
        for (final o in options)
          if (o.build(context, ref, scope) case final row?) row,
      ],
    );
  }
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
    final (:teacher, :chosen, :classes, own: mine) = ref.watch(
      readerClassChoiceProvider(chapterKey),
    );
    final followed = ref
        .watch(chapterFollowIndexProvider(chapterKey))
        .value
        ?.followed;
    final downloads = ref.watch(downloadsSupportedProvider);
    final content = ref.watch(contentDataSourceProvider);
    return ClassSheet(
      classes: classes,
      selectedId: chosen?.id,
      parts: ref.watch(classPartsProvider(chapterKey)).value ?? const {},
      unfollowed: {
        for (final c in classes)
          if (followed != null && !followed.contains(c.id)) c.id,
      },
      onSelect: onSelect,
      title: teacher?.title,
      header: downloads && teacher != null && mine.length >= 2
          ? GroupDownloadBar(
              title: context.l10n.allClassesOnChapter(mine.length),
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
  const _ChapterNav({this.previous, this.next});

  final _ChapterLink? previous;
  final _ChapterLink? next;

  @override
  Widget build(BuildContext context) {
    // Each takes at most half the row, so long names never overflow it.
    Widget button(_ChapterLink link, IconData icon, IconAlignment side) =>
        TextButton.icon(
          onPressed: link.open,
          icon: Icon(icon),
          label: Text(link.name, overflow: TextOverflow.ellipsis),
          iconAlignment: side,
        );
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: switch (previous) {
              final link? => button(
                link,
                Icons.chevron_left,
                IconAlignment.start,
              ),
              null => const SizedBox.shrink(),
            },
          ),
          Flexible(
            child: switch (next) {
              final link? => button(
                link,
                Icons.chevron_right,
                IconAlignment.end,
              ),
              null => const SizedBox.shrink(),
            },
          ),
        ],
      ),
    );
  }
}

typedef _ChapterLink = ({String name, VoidCallback open});
