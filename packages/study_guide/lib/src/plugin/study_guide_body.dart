import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';

import '../data/study_settings.dart';
import '../data/study_source.dart';
import '../logic/audio_anchors.dart';
import '../logic/class_starts.dart';
import '../logic/guide_choice.dart';
import '../providers/study_providers.dart';
import '../widgets/guide_parts.dart';
import '../widgets/secret_hold.dart';
import '../widgets/split_layout.dart';
import '../widgets/study_guide_pane.dart';
import 'scroll_together.dart';

/// Whether the reader shows the study guide view on chapter [key]: the
/// preference on and a guide loaded for it.
final studyGuideShownProvider = Provider.autoDispose.family<bool, String>(
  (ref, key) =>
      ref.watch(studyGuideViewPref.provider) &&
      ref.watch(studyGuideProvider(key)).value != null,
  name: 'studyGuideShown',
);

/// The guide the view shows on chapter [key], or why none; null while the view
/// is off, so that nothing is read for it: a library finds a chapter's guides
/// in the notes of all its classes ([LibraryStudySource]).
final _viewChoiceProvider = Provider.autoDispose.family<GuideChoice?, String>(
  (ref, key) => ref.watch(studyGuideViewPref.provider)
      ? ref.watch(studyGuideChoiceProvider(key))
      : null,
  name: 'studyViewChoice',
);

/// The reader's body with the study guide (the plugin's `wrapBody`): the
/// text alone until the view is on and there is a guide, then the text and
/// the guide split ([SplitLayout]). The text stays mounted either way; a
/// change of layout or of the split goes through the reader's reflow, so
/// the text keeps its place. With both panes in view and the preference
/// on, they are kept scrolled together ([ScrollTogether]).
class StudyGuideBody extends ConsumerStatefulWidget {
  const StudyGuideBody({super.key, required this.scope, required this.text});

  final ReaderScope scope;
  final Widget text;

  @override
  ConsumerState<StudyGuideBody> createState() => _StudyGuideBodyState();
}

class _StudyGuideBodyState extends ConsumerState<StudyGuideBody> {
  late bool _shown;

  /// The share while the divider is dragged (persisted when it ends).
  double? _dragged;

  /// Classes the "no study guide" note was shown for.
  final _noted = <String>{};

  final _paneKey = GlobalKey<StudyGuidePaneState>();
  late final _together = ScrollTogether(scope: widget.scope, pane: _paneKey);

  String get _key => widget.scope.chapterKey;

  @override
  void initState() {
    super.initState();
    _shown = ref.read(studyGuideShownProvider(_key));
    ref.listenManual(studyGuideShownProvider(_key), (_, shown) {
      if (shown == _shown) return;
      widget.scope.reflow(() async {
        if (mounted) setState(() => _shown = shown);
      });
    });
    ref.listenManual<GuideChoice?>(_viewChoiceProvider(_key), _onChoice);
  }

  @override
  void dispose() {
    _together.dispose();
    super.dispose();
  }

  /// A class with no guide here took over from one with a guide: the view
  /// gives way to the text, once said per class.
  void _onChoice(GuideChoice? previous, GuideChoice? next) {
    if (previous is! GuideShown ||
        next is! NoGuide ||
        next.reason != NoGuideReason.playingHasNone) {
      return;
    }
    final lecture = ref.read(playbackProvider).currentLecture?.id;
    if (lecture == null || !_noted.add(lecture)) return;
    widget.scope.note(context.l10n.noGuideForClass);
  }

  TextPref<double> _prefFor(SplitMode mode) =>
      mode == SplitMode.sideBySide ? studySideRatioPref : studyStackRatioPref;

  void _drag(double ratio) =>
      widget.scope.reflow(() async => setState(() => _dragged = ratio));

  void _save(SplitMode mode, double? ratio) {
    final r = ratio ?? _dragged;
    widget.scope.reflow(() async {
      if (r != null) await ref.read(_prefFor(mode).provider.notifier).set(r);
      if (mounted) setState(() => _dragged = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_shown) {
      _together.enabled = false;
      return widget.text;
    }
    final linked = ref.watch(studyScrollTogetherPref.provider);
    _together.jump = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final mode = splitModeFor(box.biggest);
        // The guide alone: nothing to keep together.
        _together.layout = mode;
        _together.enabled = linked && mode != SplitMode.guideOnly;
        final pref = _prefFor(mode);
        final fallback = mode == SplitMode.sideBySide
            ? defaultSideRatio
            : defaultStackRatio;
        final ratio = clampTextRatio(
          _dragged ?? ref.watch(pref.provider),
          fallback: fallback,
        );
        return SplitLayout(
          mode: mode,
          ratio: ratio,
          text: TogetherWatch(
            together: _together,
            pane: TogetherPane.text,
            child: widget.text,
          ),
          guide: TogetherWatch(
            together: _together,
            pane: TogetherPane.guide,
            child: StudyGuidePaneBinding(
              scope: widget.scope,
              paneKey: _paneKey,
              onJumped: _together.contentsJump,
            ),
          ),
          onRatio: _drag,
          onRatioEnd: () => _save(mode, null),
          onReset: () => _save(mode, fallback),
          linked: linked,
          onLinked: (on) =>
              ref.read(studyScrollTogetherPref.provider.notifier).set(on),
        );
      },
    );
  }
}

/// [StudyGuidePane] bound to the guide, the class in the player and the
/// reader: its plays, reveals and chapter links go through the reader's
/// scope and routes.
class StudyGuidePaneBinding extends ConsumerStatefulWidget {
  const StudyGuidePaneBinding({
    super.key,
    required this.scope,
    this.paneKey,
    this.onJumped,
  });

  final ReaderScope scope;

  /// The pane's key (its owner keeps it in step with the text).
  final GlobalKey<StudyGuidePaneState>? paneKey;

  /// A contents row shown in the guide: the item it went to.
  final ValueChanged<int>? onJumped;

  @override
  ConsumerState<StudyGuidePaneBinding> createState() =>
      _StudyGuidePaneBindingState();
}

class _StudyGuidePaneBindingState extends ConsumerState<StudyGuidePaneBinding> {
  /// The current block's progress: only its rail repaints with it.
  final _progress = ValueNotifier<double?>(null);

  /// The phrases the class is saying: only their rows listen to it.
  final _said = ValueNotifier<PhrasesSaid?>(null);

  /// The class in the player and its position (null while pending): what a
  /// play from the guide holds on lasts while the class is in it.
  final _playerAt = ValueNotifier<(String?, double?)>((null, null));

  Chapter? _chapter;
  Map<String, String> _lineText = const {};

  String get _key => widget.scope.chapterKey;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      studyBlockProgressProvider(_key),
      (_, p) => _progress.value = p,
      fireImmediately: true,
    );
    ref.listenManual(
      studyPhrasesSaidProvider(_key),
      (_, said) => _said.value = said,
      fireImmediately: true,
    );
    ref.listenManual(
      playbackProvider.select(
        (s) => (
          s.currentLecture?.id,
          isPositionPending(s) ? null : secondsOf(s.position),
        ),
      ),
      (_, at) => _playerAt.value = at,
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _progress.dispose();
    _said.dispose();
    _playerAt.dispose();
    super.dispose();
  }

  Map<String, String> _textOf(Chapter? chapter) {
    if (chapter == null) return const {};
    if (!identical(chapter, _chapter)) {
      _chapter = chapter;
      _lineText = {
        for (final g in chapterParagraphs(chapter))
          for (final l in g.lines) l.id: l.text,
      };
    }
    return _lineText;
  }

  ChapterLink? _link(String? key, List<String> keys) {
    if (key == null) return null;
    final i = keys.indexOf(key);
    return (
      key: key,
      label: switch (chapterNumber(key)) {
        final n? => context.l10n.continuesInChapter(n),
        null => i < 0 ? key : ref.watch(chapterNameProvider)(key, i),
      },
    );
  }

  void _open(String key) {
    final router = GoRouter.maybeOf(context);
    router?.go(TextRoutes.chapter(key));
  }

  @override
  Widget build(BuildContext context) {
    final guide = ref.watch(studyGuideProvider(_key)).value;
    if (guide == null) return const SizedBox.shrink();
    final choice = ref.watch(studyGuideChoiceProvider(_key));
    final now = ref.watch(studyNowProvider(_key));
    final scale = ref.watch(textSettingsProvider.select((s) => s.fontScale));
    final lineText = _textOf(ref.watch(chapterProvider(_key)).value);
    final follow = ref.watch(chapterFollowIndexProvider(_key));
    final index = follow.value;
    final lectures = [for (final l in guide.ref.entry.lectures) l.id];
    final titles = {
      for (final id in lectures)
        id:
            index?.lecture(id)?.title ??
            // Not a class the text is aligned to: the catalog's title.
            (follow.hasValue
                ? ref.watch(lectureProvider(id)).value?.title
                : null),
    };
    final keys = ref.watch(chapterKeysProvider).value ?? const <String>[];
    // The text's own previous and next: of this book, in an app of many.
    final siblings =
        ref.watch(siblingChapterKeysProvider(_key)).value ?? const <String>[];
    final at = siblings.indexOf(_key);
    final name = ref.watch(chapterNameProvider);
    ChapterLink? neighbour(int i) => i >= 0 && i < siblings.length
        ? (key: siblings[i], label: name(siblings[i], i))
        : null;
    return StudyGuidePane(
      key: widget.paneKey,
      guide: guide.chapter,
      teacher: guide.ref.series.teacher,
      notices: guideNotices(context.l10n, guide.notices, lectures),
      lectures: lectures,
      playing: choice is GuideShown ? choice.playing : null,
      currentBlock: now?.block,
      continuesIn: _link(now?.continuesIn, keys),
      current: widget.scope.current,
      plays: widget.scope.plays,
      taps: widget.scope.taps,
      progress: _progress,
      said: _said,
      lineText: lineText,
      lectureTitle: (id) => lectureDividerTitle(id, titles[id]),
      previous: at > 0 ? neighbour(at - 1) : null,
      next: at >= 0 ? neighbour(at + 1) : null,
      fontScale: scale,
      initialLine: widget.scope.openedAt,
      showTranslation: ref.watch(studyTranslationPref.provider),
      classStarts: {
        for (final MapEntry(key: block, value: start)
            in ref.watch(studyClassStartsProvider(_key)).entries)
          block: (
            lecture: start.lectureId,
            start: secondsOf(start.start),
            label: classStartLabel(
              context.l10n,
              start,
              before: context.l10n.thisBlock,
            ),
          ),
      },
      playerAt: _playerAt,
      timelineOf: guide.timelineOf,
      // From the first of a class here, the text's rule for a class's
      // first line: a short lead-in is played, a longer one offered; a
      // "Start of class" row plays from there as is.
      onPlay: (lecture, start, {asIs = false}) => widget.scope.playAt(
        lecture,
        Duration(milliseconds: (start * 1000).round()),
        first: !asIs && isFirstInGuide(guide.timelineOf(lecture), start),
      ),
      onReveal: widget.scope.revealLine,
      onOpenChapter: _open,
      // Resumed here: the text's following too, if the guide held it.
      onFollowResumed: widget.scope.resumeFollow,
      onJumped: widget.onJumped,
    );
  }
}

/// "Study guide view" in the reading options, with why it can or can't
/// show here. Held long enough ([SecretHold]), it unlocks the advanced
/// series' guides, or locks them again; once unlocked, their switch
/// ([StudyAdvancedSwitch]) shows under it.
class StudyGuideOption extends ReadingOption {
  const StudyGuideOption({
    this.hasTranslation = true,
    this.claimAfter = const Duration(seconds: 1),
    this.holdFor = const Duration(seconds: 20),
  });

  /// Whether the guides translate the text as well as explain it.
  final bool hasTranslation;

  /// [SecretHold]'s durations.
  final Duration claimAfter;
  final Duration holdFor;

  @override
  Widget? build(BuildContext context, WidgetRef ref, ReaderScope scope) {
    final on = ref.watch(studyGuideViewPref.provider);
    final choice = ref.watch(studyGuideChoiceProvider(scope.chapterKey));
    final loaded = ref.watch(studyGuideProvider(scope.chapterKey));
    final unlocked = ref.watch(studyAdvancedUnlockedPref.provider);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SecretHold(
          claimAfter: claimAfter,
          holdFor: holdFor,
          onHeld: () => toggleStudyAdvancedUnlock(context, ref),
          child: SwitchListTile(
            key: const ValueKey('reading-study-guide'),
            title: Text(context.l10n.studyGuideView),
            subtitle: Text(
              studyGuideAvailability(
                context.l10n,
                choice,
                guideLoaded: loaded.value != null,
                guideLoading: loaded.isLoading,
                wide: wide,
                hasTranslation: hasTranslation,
                byChapter: ref.watch(studySourceProvider) is LibraryStudySource,
              ),
            ),
            value: on,
            // The body reflows itself when the view comes or goes.
            onChanged: (v) =>
                ref.read(studyGuideViewPref.provider.notifier).set(v),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          alignment: AlignmentDirectional.topCenter,
          child: unlocked
              ? const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: StudyAdvancedSwitch(),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// Unlocks the advanced series' guides (and turns them on), or, when they
/// are unlocked, locks them again (and turns them off); says so with a
/// buzz and to a screen reader.
@visibleForTesting
Future<void> toggleStudyAdvancedUnlock(
  BuildContext context,
  WidgetRef ref,
) async {
  final unlock = !ref.read(studyAdvancedUnlockedPref.provider);
  final view = View.of(context);
  final words = context.l10n;
  final direction = Directionality.of(context);
  unawaited(HapticFeedback.heavyImpact());
  await ref.read(studyAdvancedUnlockedPref.provider.notifier).set(unlock);
  await ref.read(studyAdvancedPref.provider.notifier).set(unlock);
  await SemanticsService.sendAnnouncement(
    view,
    unlock ? words.advancedUnlocked : words.advancedHidden,
    direction,
  );
}

/// "Advanced study guides": whether the guides of the advanced series
/// (named under it) are shown. Only in the reading options once unlocked.
class StudyAdvancedSwitch extends ConsumerWidget {
  const StudyAdvancedSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final series = ref.watch(studyTiersProvider).value?.advancedSeries;
    return SwitchListTile(
      key: const ValueKey('reading-study-advanced'),
      title: Text(context.l10n.advancedGuides),
      subtitle: Text(switch (series) {
        null => context.l10n.checkingAdvanced,
        [] => context.l10n.noneAvailable,
        final s => s.map(studySeriesShortName).join('; '),
      }),
      value: ref.watch(studyAdvancedPref.provider),
      onChanged: (v) => ref.read(studyAdvancedPref.provider.notifier).set(v),
      contentPadding: EdgeInsets.zero,
    );
  }
}

/// "Translation" in the reading options, under "Study guide view" while
/// that is on: whether the guide shows its passages' translation.
class StudyTranslationOption extends ReadingOption {
  const StudyTranslationOption();

  @override
  Widget? build(BuildContext context, WidgetRef ref, ReaderScope scope) {
    if (!ref.watch(studyGuideViewPref.provider)) return null;
    return SwitchListTile(
      key: const ValueKey('reading-study-translation'),
      title: Text(context.l10n.translationInGuide),
      subtitle: Text(context.l10n.translationInGuideDetail),
      value: ref.watch(studyTranslationPref.provider),
      onChanged: (v) => ref.read(studyTranslationPref.provider.notifier).set(v),
      contentPadding: EdgeInsets.zero,
    );
  }
}

/// "Keep text and guide together" in the reading options, after
/// "Translation" while the view is on: whether scrolling one pane brings
/// the other to the same passage (the divider's chain link flips it too).
class StudyScrollTogetherOption extends ReadingOption {
  const StudyScrollTogetherOption();

  @override
  Widget? build(BuildContext context, WidgetRef ref, ReaderScope scope) {
    if (!ref.watch(studyGuideViewPref.provider)) return null;
    return SwitchListTile(
      key: const ValueKey('reading-study-together'),
      title: Text(context.l10n.keepTogether),
      subtitle: Text(context.l10n.scrollTogetherDetail),
      value: ref.watch(studyScrollTogetherPref.provider),
      onChanged: (v) =>
          ref.read(studyScrollTogetherPref.provider.notifier).set(v),
      contentPadding: EdgeInsets.zero,
    );
  }
}

/// The option's subtitle for [choice]: what the view shows, or why it
/// can't show here. [byChapter]: the guides known are this chapter's only
/// ([LibraryStudySource]).
@visibleForTesting
String studyGuideAvailability(
  AppLocalizations words,
  GuideChoice choice, {
  bool guideLoaded = true,
  bool guideLoading = false,
  bool wide = false,
  bool hasTranslation = true,
  bool byChapter = false,
}) => switch (choice) {
  GuideShown() when guideLoaded || guideLoading => switch ((
    hasTranslation,
    wide,
  )) {
    (true, true) => words.guideTranslationBeside,
    (true, false) => words.guideTranslationUnder,
    (false, true) => words.guideExplanationBeside,
    (false, false) => words.guideExplanationUnder,
  },
  GuideShown() => words.needsConnection,
  NoGuide(reason: NoGuideReason.loading) => words.checkingGuide,
  NoGuide(reason: NoGuideReason.unreachable) => words.needsConnection,
  NoGuide(guided: []) when byChapter => words.noGuideOnChapter,
  NoGuide(:final guided) =>
    guided.isEmpty
        ? words.guideOnlySome
        : words.guideOnlySomeList(_guidedList(words, guided)),
};

/// Each series with its chapters, where they go by number; else its name.
String _guidedList(AppLocalizations words, List<StudyIndexSeries> guided) => {
  for (final s in guided)
    if ([for (final c in s.chapters) ?chapterNumber(c.chapter)] case final ns)
      ns.isEmpty
          ? isolated(studySeriesShortName(s))
          : words.seriesChapters(
              isolated(studySeriesShortName(s)),
              ns.toSet().length,
              chapterRanges(ns),
            ),
}.join('; ');

/// A series' name in a sentence: its title without the catalog's
/// "Series (Level)" ("Rabbi Markel Series (Advanced)" reads "Rabbi Markel,
/// Advanced"), else its teacher, else its id.
String studySeriesShortName(StudyIndexSeries series) {
  final title = series.title.trim();
  if (title.isEmpty) return series.teacher.isEmpty ? series.id : series.teacher;
  final m = RegExp(r'^(.*?)\s*(?:\bSeries\b\s*)?\(([^()]+)\)$')
      .firstMatch(title);
  if (m == null) return title.replaceFirst(RegExp(r'\s+Series$'), '');
  final name = m.group(1)!.trim();
  return name.isEmpty ? m.group(2)!.trim() : '$name, ${m.group(2)!.trim()}';
}
