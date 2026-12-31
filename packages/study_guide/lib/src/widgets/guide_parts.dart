import 'package:flutter/foundation.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell_plugin.dart';

import '../model/inline_markdown.dart';
import '../model/study_model.dart';
import 'block_view.dart';
import 'phrase_table.dart';
import 'prose.dart';
import 'study_colors.dart';

/// The guide's status line, short enough for a phone's pane: "Rabbi Yossi
/// Markel · AI draft, not reviewed".
String guideStatusLine(
  AppLocalizations words, {
  String? teacher,
  String? status,
  String? provenance,
}) {
  final ai = provenance == 'generated';
  final parts = <String>[
    switch (status) {
      'draft' || null => ai ? words.aiDraft : words.draft,
      'edited' => ai ? words.editedAiDraft : words.edited,
      'reviewed' => words.reviewed,
      final s => s,
    },
    if (status != 'reviewed') words.notReviewed,
  ];
  return [if (teacher != null) directed(teacher), parts.join(', ')].join(' · ');
}

/// One of the overview's play buttons: where class [lecture] (number
/// [ordinal] of the guide's) sums the chapter up.
typedef OverviewPlay = ({BlockPlay play, int ordinal, String lecture});

/// The guide's header: its title, whose it is and how far along, the way
/// into its contents ([onContents]), and the chapter overview, folded
/// until opened; opened, under it, "Hear him sum it up" with a play
/// button for each place the class does ([overviewPlays]).
class GuideHeader extends StatelessWidget {
  const GuideHeader({
    super.key,
    required this.guide,
    this.teacher,
    this.notices = const [],
    required this.fontScale,
    required this.overviewOpen,
    required this.onOverview,
    this.overviewPlays = const [],
    this.compact = false,
    this.onContents,
  });

  /// Opens the guide's contents; null for none (a guide without sections).
  final VoidCallback? onContents;

  final List<OverviewPlay> overviewPlays;

  final StudyGuide guide;
  final String? teacher;

  /// Said under the title ([guideNotices]).
  final List<String> notices;
  final double fontScale;

  /// A narrow pane (a phone's): a smaller title.
  final bool compact;
  final bool overviewOpen;
  final VoidCallback onOverview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final InlineText? overview = guide.overview.trim().isEmpty
        ? null
        : guide.overviewText;
    final button = TextButton.styleFrom(
      minimumSize: const Size(40, 40),
      padding: EdgeInsets.zero,
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            guide.title,
            style: () {
              final title = compact
                  ? theme.textTheme.titleMedium
                  : theme.textTheme.titleLarge;
              return title?.copyWith(
                fontSize: (title.fontSize ?? 22) * fontScale,
              );
            }(),
          ),
          const SizedBox(height: 4),
          InterfaceDirection(
            child: Text(
              guideStatusLine(
                context.l10n,
                teacher: teacher,
                status: guide.status.json,
                provenance: guide.provenance?.method.json,
              ),
              style: quiet,
            ),
          ),
          if (guide.isStale)
            InterfaceDirection(
              child: Text(context.l10n.textChanged, style: quiet),
            ),
          for (final notice in notices)
            GuideNotice(notice, style: quiet, folds: compact),
          if (overview != null || onContents != null)
            SelectionContainer.disabled(
              child: Wrap(
                spacing: 16,
                children: [
                  if (overview != null)
                    MergeSemantics(
                      child: Semantics(
                        expanded: overviewOpen,
                        child: TextButton.icon(
                          onPressed: onOverview,
                          icon: Icon(
                            overviewOpen
                                ? Icons.expand_less
                                : Icons.chevron_right,
                          ),
                          label: Text(context.l10n.chapterOverview),
                          style: button,
                        ),
                      ),
                    ),
                  if (onContents case final open?)
                    TextButton.icon(
                      key: const ValueKey('study-contents'),
                      onPressed: open,
                      icon: const Icon(Icons.toc),
                      label: Text(context.l10n.contents),
                      style: button,
                    ),
                ],
              ),
            ),
          if (overview != null) ...[
            if (overviewOpen)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Prose(
                  overview,
                  style: guideProseStyle(context, fontScale),
                ),
              ),
            if (overviewOpen && overviewPlays.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      context.l10n.hearSumUp,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    for (final o in overviewPlays)
                      PlayPill(
                        play: o.play,
                        text: overviewPlays.any((p) => p.lecture != o.lecture)
                            ? context.l10n.classOrdinalAt(
                                o.ordinal,
                                clockTime(o.play.start),
                              )
                            : clockTime(o.play.start),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// [byClass] (a notice for each class it is about) as the header says it:
/// each text once, naming its classes by their numbers in [lectures] when
/// it isn't about all of them.
List<String> guideNotices(
  AppLocalizations words,
  Map<String, String> byClass,
  List<String> lectures,
) {
  // A guide of a chapter that no class was recorded on.
  if (lectures.isEmpty) return byClass.values.toSet().toList();
  final classes = <String, List<int>>{};
  for (final (i, l) in lectures.indexed) {
    if (byClass[l] case final notice?) (classes[notice] ??= []).add(i + 1);
  }
  return [
    for (final MapEntry(key: notice, value: numbers) in classes.entries)
      numbers.length == lectures.length
          ? notice
          : words.classesNotice(
              numbers.length,
              numbers.join(', '),
              isolated(notice),
            ),
  ];
}

/// A notice above the guide. On a narrow pane it [folds]: its first two
/// lines, all of it when tapped.
class GuideNotice extends StatefulWidget {
  const GuideNotice(this.text, {super.key, this.style, this.folds = false});

  final String text;
  final TextStyle? style;
  final bool folds;

  @override
  State<GuideNotice> createState() => _GuideNoticeState();
}

class _GuideNoticeState extends State<GuideNotice> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final folded = widget.folds && !_open;
    final text = Text(
      widget.text,
      style: widget.style?.copyWith(fontStyle: FontStyle.italic),
      textDirection: guideTextDirection(widget.text),
      maxLines: folded ? 2 : null,
      overflow: folded ? TextOverflow.ellipsis : null,
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 4, end: 8),
      child: widget.folds
          ? Semantics(
              button: true,
              expanded: _open,
              child: InkWell(
                onTap: () => setState(() => _open = !_open),
                child: text,
              ),
            )
          : text,
    );
  }
}

/// A section's title: tapping it folds or unfolds the section. While the
/// class is on a block inside it, folded, it carries the now-playing rail.
class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    required this.collapsed,
    required this.onToggle,
    required this.fontScale,
    this.isCurrent = false,
    this.progress,
    this.play,
  });

  final String title;
  final bool collapsed;
  final VoidCallback onToggle;

  /// Plays the section from its first item the class says
  /// (`sectionStart`), or null when none is anchored.
  final BlockPlay? play;
  final double fontScale;
  final bool isCurrent;
  final ValueListenable<double?>? progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reader = ReaderColors.of(context);
    final row = Row(
      children: [
        Expanded(
          child: Text(
            title,
            textDirection: guideTextDirection(title),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize:
                  (theme.textTheme.titleMedium?.fontSize ?? 16) * fontScale,
            ),
          ),
        ),
        if (play case final play?)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8, end: 4),
            child: PlayPill(
              play: play,
              text: clockTime(play.start),
              label: switch (play.otherClass) {
                final other? => context.l10n.playSectionClass(
                  other,
                  clockTime(play.start),
                ),
                null => context.l10n.playSection(clockTime(play.start)),
              },
            ),
          ),
        Icon(collapsed ? Icons.expand_more : Icons.expand_less),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: SelectionContainer.disabled(
        child: Semantics(
          container: true,
          button: true,
          expanded: !collapsed,
          selected: isCurrent,
          child: InkWell(
            onTap: onToggle,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Container(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 12, 6),
                color: isCurrent
                    ? reader.followFill.withValues(
                        alpha: reader.followFill.a * 0.6,
                      )
                    : null,
                child: isCurrent
                    ? CustomPaint(
                        painter: RailPainter(
                          progress: progress,
                          color: reader.followBar,
                          textDirection: Directionality.of(context),
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(start: 10),
                          child: row,
                        ),
                      )
                    : row,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A section's "In short": a quiet callout.
class SectionSummary extends StatelessWidget {
  const SectionSummary({
    super.key,
    required this.summary,
    required this.fontScale,
  });

  final InlineText summary;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final style = guideProseStyle(context, fontScale);
    return Container(
      margin: const EdgeInsetsDirectional.fromSTEB(16, 6, 8, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: StudyColors.of(context).calloutFill,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Prose(
        summary,
        style: style,
        lead: TextSpan(
          text: context.l10n.among(context.l10n.inShort),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

/// The first few words of [line] (an incipit): up to [words], with an
/// ellipsis when cut.
String incipitOf(String line, {int words = 5}) {
  final all = line.trim().split(RegExp(r'\s+'));
  if (all.length <= words) return all.join(' ');
  return '${all.take(words).join(' ')}…';
}

/// A passage's header: its incipit, which shows its first line in the text
/// when tapped, with a dot while the class reads one of its [lines]. A
/// passage the class doesn't record says so.
class PassageHeader extends StatelessWidget {
  const PassageHeader({
    super.key,
    required this.lines,
    required this.current,
    required this.fontScale,
    this.incipit,
    this.onReveal,
    this.skip,
  });

  final List<String> lines;
  final ValueListenable<Set<String>> current;
  final double fontScale;

  /// Null when none of its lines is in the chapter (a stale guide).
  final String? incipit;
  final VoidCallback? onReveal;
  final StudyGuidePassageSkipReason? skip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reader = ReaderColors.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontStyle: FontStyle.italic,
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: BlockView.marginWidth,
        top: 14,
        end: 4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (incipit != null)
            Row(
              children: [
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      incipit!,
                      style: guideHebrewStyle(
                        context,
                        fontScale,
                      ).copyWith(color: theme.colorScheme.onSurface),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                // Just before the Hebrew (its start, on the right), beside
                // the "Show in text" button.
                ListenableSelector<bool>(
                  listenable: current,
                  select: () => lines.any(current.value.contains),
                  builder: (context, on, _) => Semantics(
                    label: on ? context.l10n.beingRead : null,
                    child: AnimatedContainer(
                      key: const ValueKey('study-passage-dot'),
                      duration: const Duration(milliseconds: 250),
                      width: 8,
                      height: 8,
                      margin: const EdgeInsetsDirectional.only(start: 8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: on
                            ? reader.followBar
                            : reader.followBar.withValues(alpha: 0),
                      ),
                    ),
                  ),
                ),
                if (onReveal != null)
                  SelectionContainer.disabled(
                    child: IconButton(
                      onPressed: onReveal,
                      tooltip: context.l10n.showInText,
                      icon: const Icon(Icons.arrow_outward, size: 20),
                    ),
                  )
                else
                  const SizedBox(width: 8),
              ],
            ),
          if (skip == StudyGuidePassageSkipReason.noRecording)
            Text(context.l10n.noClassCovers, style: muted),
        ],
      ),
    );
  }
}

/// The name of class [lectureId] on a lecture divider: its catalog
/// [title], unless that only numbers it ("Part 2", "Class 3"), which says
/// nothing of which recording it is; then its file's label ("Tape015
/// Side1" of "059 Tape015-Side1-Ch9.mp3"). Null when neither says more.
String? lectureDividerTitle(String lectureId, String? title) {
  final t = title?.trim();
  final generic =
      t == null ||
      t.isEmpty ||
      RegExp(
        r'^(part|class|lecture|shiur|tape|side)\s*\d+$',
        caseSensitive: false,
      ).hasMatch(t);
  if (!generic) return t;
  var label = lectureId.replaceFirst(RegExp(r'\.[A-Za-z0-9]{2,4}$'), '');
  label = label.replaceFirst(RegExp(r'^\d+[\s_-]*'), '');
  label = label.replaceFirst(
    RegExp(r'[\s_-]*ch(apter)?[\s_-]*\d+$', caseSensitive: false),
    '',
  );
  label = label.replaceAll(RegExp(r'[\s_-]+'), ' ').trim();
  if (label.isNotEmpty) return label;
  return (t == null || t.isEmpty) ? null : t;
}

/// Where the guide moves on to another of its classes: "Class 2 · Tape015
/// Side1" ([lectureDividerTitle]).
class LectureDivider extends StatelessWidget {
  const LectureDivider({super.key, required this.ordinal, this.title});

  final int ordinal;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 22, 8, 4),
      child: Semantics(
        container: true,
        header: true,
        child: Row(
          children: [
            Text(
              [context.l10n.classOrdinal(ordinal), ?title].join(' · '),
              style: style,
            ),
            const SizedBox(width: 8),
            Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
          ],
        ),
      ),
    );
  }
}

/// A link to another chapter.
typedef ChapterLink = ({String key, String label});

/// The guide's foot: the previous and next chapters.
class GuideFooter extends StatelessWidget {
  const GuideFooter({
    super.key,
    this.previous,
    this.next,
    required this.onOpen,
  });

  final ChapterLink? previous;
  final ChapterLink? next;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 24, 8, 48),
    // Each takes at most half the row, so long names wrap instead of
    // overflowing it.
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: switch (previous) {
            final p? => TextButton.icon(
              onPressed: () => onOpen(p.key),
              icon: const Icon(Icons.chevron_left),
              label: Text(
                p.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            null => const SizedBox.shrink(),
          },
        ),
        Flexible(
          child: switch (next) {
            final n? => TextButton.icon(
              onPressed: () => onOpen(n.key),
              icon: const Icon(Icons.chevron_right),
              label: Text(
                n.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              iconAlignment: IconAlignment.end,
            ),
            null => const SizedBox.shrink(),
          },
        ),
      ],
    ),
  );
}

/// The pinned bar at the guide's foot once the class is past its last block
/// here and reads on: "The class continues in chapter 10 · Open".
class ContinueBar extends StatelessWidget {
  const ContinueBar({super.key, required this.label, required this.onOpen});

  final String label;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 8, 4),
          child: Row(
            children: [
              Expanded(child: Text(label)),
              TextButton(onPressed: onOpen, child: Text(context.l10n.open)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A short fade under the [SectionStrip], in its colour: the line of the
/// guide the strip cuts through fades out instead of showing the halves
/// of its glyphs.
class SectionStripFade extends StatelessWidget {
  const SectionStripFade({super.key});

  static const height = 14.0;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainer;
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

/// The strip pinned at the top of the guide: the title of the section
/// being read, once its own title has scrolled away. Tapping it opens the
/// guide's contents ([onContents]); its own button folds the section
/// ([onFold]).
class SectionStrip extends StatelessWidget {
  const SectionStrip({
    super.key,
    required this.title,
    required this.onContents,
    required this.onFold,
  });

  final String title;
  final VoidCallback onContents;
  final VoidCallback onFold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainer,
      child: Row(
        children: [
          Expanded(
            // Its ink well's tap and focus kept (Tab reaches it), the
            // visible title left to the label.
            child: Semantics(
              container: true,
              button: true,
              label: context.l10n.openContentsOf(title),
              child: InkWell(
                key: const ValueKey('study-strip-contents'),
                onTap: onContents,
                child: ExcludeSemantics(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        12,
                        8,
                        4,
                        8,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.toc,
                            size: 18,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              title,
                              textDirection: guideTextDirection(title),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          MergeSemantics(
            child: Semantics(
              expanded: true,
              child: IconButton(
                onPressed: onFold,
                tooltip: context.l10n.foldSection,
                constraints: const BoxConstraints.tightFor(
                  width: 40,
                  height: 40,
                ),
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.expand_less, size: 20),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

/// A small play button with its [text] beside the icon (a section's, the
/// overview's): filled for the class playing, hollow for another. Its
/// semantics label is [label], by default the block buttons' ("Play from
/// 4:28", "Play class 059 from 2:14").
class PlayPill extends StatelessWidget {
  const PlayPill({
    super.key,
    required this.play,
    required this.text,
    this.label,
  });

  final BlockPlay play;
  final String text;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final reader = ReaderColors.of(context);
    final theme = Theme.of(context);
    final other = play.otherClass != null;
    final semantic = label ?? GuidePlayButton.labelOf(context.l10n, play);
    return SelectionContainer.disabled(
      child: Tooltip(
        message: semantic,
        excludeFromSemantics: true,
        // The button's node keeps the ink well's tap and focus (so a
        // screen reader can press it and Tab reaches it); only the
        // visible text is left out, the label saying it.
        child: Semantics(
          container: true,
          button: true,
          label: semantic,
          child: Material(
            color: other ? Colors.transparent : reader.playFill,
            shape: StadiumBorder(
              side: BorderSide(
                color: other ? reader.otherBorder : reader.playBorder,
                width: other ? 1.5 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: play.onPressed,
              child: ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 32),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(6, 4, 10, 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          other
                              ? Icons.play_arrow_outlined
                              : Icons.play_arrow_rounded,
                          size: 18,
                          color: other ? reader.otherIcon : reader.playIcon,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          text,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
