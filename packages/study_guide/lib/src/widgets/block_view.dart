import 'package:flutter/foundation.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart'
    show ClassStartRow, LineClassStart;

import '../logic/audio_anchors.dart' show clockTime;
import '../model/study_model.dart';
import 'prose.dart';
import 'study_colors.dart';

export '../logic/audio_anchors.dart' show clockTime;

/// What a block's kind is called, for its lead and its semantics label.
String kindLabel(AppLocalizations words, StudyGuideBlockKind kind) =>
    switch (kind) {
      StudyGuideBlockKind.explanation => words.kindExplanation,
      StudyGuideBlockKind.mashal => words.kindMashal,
      StudyGuideBlockKind.keypoint => words.kindKeypoint,
      StudyGuideBlockKind.question => words.kindQuestion,
      StudyGuideBlockKind.story => words.kindStory,
      StudyGuideBlockKind.avodah => words.kindAvodah,
      StudyGuideBlockKind.aside => words.kindAside,
      StudyGuideBlockKind.digression => words.kindDigression,
      StudyGuideBlockKind.recap => words.kindRecap,
    };

/// The guide's English at the reader's text size: the app's sans at
/// bodyLarge, 16 at size 1, line height 1.5.
TextStyle guideProseStyle(BuildContext context, double fontScale) {
  final theme = Theme.of(context);
  return (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(
    fontSize: 16 * fontScale,
    height: 1.5,
    color: theme.colorScheme.onSurface,
  );
}

/// A play button of the guide (a block's, a phrase's, a section's, the
/// overview's): plays the class from where it was said.
final class BlockPlay {
  const BlockPlay({
    required this.start,
    required this.onPressed,
    this.otherClass,
  });

  /// Seconds into the class.
  final double start;
  final VoidCallback onPressed;

  /// The class's short name when it is another than the one playing
  /// (a hollow button that switches class); null for the one playing.
  final String? otherClass;
}

/// One block of the class's teaching, drawn by its kind (the design's
/// §2.5): plain prose, a tinted card (mashal, story), an outlined
/// collapsible card (digression), a ruled callout (key point, in
/// practice), a question and its answer, or quieter prose (aside, recap).
///
/// [play] puts a play button with its time in the start margin. While
/// [isCurrent] (the class is on it), it is tinted and a rail beside it
/// fills with [progress]. Taps on its prose do nothing.
class BlockView extends StatelessWidget {
  const BlockView({
    super.key,
    required this.block,
    required this.index,
    required this.fontScale,
    this.isCurrent = false,
    this.progress,
    this.play,
    this.collapsed = false,
    this.onToggle,
    this.above,
    this.classStart,
  });

  final StudyGuideBlock block;

  /// Its index among the guide's blocks (its semantics identifier).
  final int index;
  final double fontScale;
  final bool isCurrent;
  final ValueListenable<double?>? progress;
  final BlockPlay? play;

  /// A digression folded to its title ([onToggle] folds and unfolds it).
  final bool collapsed;
  final VoidCallback? onToggle;

  /// Shown above the block, beside its play button and outside its tint
  /// and rail (the translation of the line being read, while it is
  /// current).
  final Widget? above;

  /// The "Start of class" row above everything, on a class's first block
  /// here when the class talks well before it.
  final LineClassStart? classStart;

  static const marginWidth = 52.0;

  bool get _isCard =>
      block.kind == StudyGuideBlockKind.mashal ||
      block.kind == StudyGuideBlockKind.story ||
      block.kind == StudyGuideBlockKind.digression;

  @override
  Widget build(BuildContext context) {
    final reader = ReaderColors.of(context);
    final label = [
      kindLabel(context.l10n, block.kind),
      ?block.title,
    ].join(': ');
    final content = Padding(
      padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
      child: _body(context),
    );
    // Always a column, so the block keeps its state when the start row
    // comes and goes.
    return Padding(
      padding: EdgeInsets.only(top: block.joins ? 2 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (classStart case final start?)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: marginWidth + 8,
                bottom: 2,
              ),
              child: ClassStartRow(start: start, size: 16 * fontScale),
            ),
          _block(context, label, content, reader),
        ],
      ),
    );
  }

  Widget _block(
    BuildContext context,
    String label,
    Widget content,
    ReaderColors reader,
  ) {
    return Semantics(
      container: true,
      label: label,
      selected: isCurrent,
      identifier: 'study-block-$index',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: marginWidth,
            child: play == null
                ? null
                : GuidePlayButton(play: play!, isCurrent: isCurrent),
          ),
          Expanded(
            child: _withAbove(
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                decoration: BoxDecoration(
                  color: isCurrent && !_isCard
                      ? reader.followFill.withValues(
                          alpha: reader.followFill.a * 0.6,
                        )
                      : reader.followFill.withValues(alpha: 0),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: isCurrent
                    ? CustomPaint(
                        painter: RailPainter(
                          progress: progress,
                          color: reader.followBar,
                          textDirection: Directionality.of(context),
                        ),
                        child: content,
                      )
                    : content,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// [block] under [above]; always a column, so the block keeps its state
  /// when [above] comes and goes.
  Widget _withAbove(Widget block) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (above case final above?)
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: above,
        ),
      block,
    ],
  );

  Widget _body(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final colors = StudyColors.of(context);
    final scheme = theme.colorScheme;
    final prose = guideProseStyle(context, fontScale);
    final quiet = prose.copyWith(
      fontSize: 14 * fontScale,
      color: scheme.onSurfaceVariant,
    );
    final bold = TextStyle(fontWeight: FontWeight.bold);
    Widget lead(String kind, Color ink) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        [kind.toUpperCase(), ?block.title].join(' · '),
        style: theme.textTheme.labelSmall?.copyWith(
          color: ink,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w600,
          fontSize: (theme.textTheme.labelSmall?.fontSize ?? 11) * fontScale,
        ),
      ),
    );
    Widget card(Color? fill, Widget child, {Color? border}) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fill,
        border: border == null ? null : Border.all(color: border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
    Widget ruled(Color rule, Widget child) => Container(
      padding: const EdgeInsetsDirectional.only(start: 12),
      decoration: BoxDecoration(
        border: BorderDirectional(start: BorderSide(color: rule, width: 3)),
      ),
      child: child,
    );
    Widget column(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );

    return switch (block.kind) {
      StudyGuideBlockKind.explanation => Prose(block.textInline, style: prose),
      StudyGuideBlockKind.mashal => card(
        colors.sageFill,
        column([
          lead(l10n.kindMashal, colors.sageInk),
          Prose(block.textInline, style: prose),
        ]),
      ),
      StudyGuideBlockKind.story => card(
        colors.slateFill,
        column([
          lead(l10n.kindStory, colors.slateInk),
          Prose(block.textInline, style: prose),
        ]),
      ),
      StudyGuideBlockKind.digression => card(
        null,
        border: scheme.outlineVariant,
        column([
          Row(
            children: [
              Expanded(
                child: lead(l10n.kindDigression, scheme.onSurfaceVariant),
              ),
              SelectionContainer.disabled(
                child: MergeSemantics(
                  child: Semantics(
                    expanded: !collapsed,
                    child: IconButton(
                      onPressed: onToggle,
                      visualDensity: VisualDensity.compact,
                      tooltip: collapsed
                          ? l10n.showDigression
                          : l10n.foldDigression,
                      icon: Icon(
                        collapsed ? Icons.expand_more : Icons.expand_less,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (collapsed)
            Text(l10n.wordCount(_words(block.textInline.plain)), style: quiet)
          else
            Prose(block.textInline, style: prose),
        ]),
      ),
      StudyGuideBlockKind.keypoint => ruled(
        scheme.onSurface,
        Prose(
          block.textInline,
          style: prose,
          lead: TextSpan(text: l10n.among(l10n.keypointLead), style: bold),
        ),
      ),
      StudyGuideBlockKind.avodah => ruled(
        colors.lilacRule,
        Prose(
          block.textInline,
          style: prose,
          lead: TextSpan(
            text: l10n.among(l10n.avodahLead),
            style: bold.copyWith(color: colors.lilacInk),
          ),
        ),
      ),
      StudyGuideBlockKind.question => column([
        SizedBox(
          width: double.infinity,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: switch (block.askedBy) {
                    StudyGuideBlockAskedBy.student => l10n.among(
                      l10n.questionStudent,
                    ),
                    StudyGuideBlockAskedBy.teacher => l10n.among(
                      l10n.questionTeacher,
                    ),
                    null => l10n.among(l10n.questionPlain),
                  },
                  style: bold,
                ),
                if (block.questionText case final q?)
                  for (final p in q.paragraphs)
                    TextSpan(
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                      ),
                      children: inlineSpans(p),
                    ),
              ],
            ),
            style: prose,
            textDirection: guideTextDirection(block.question ?? ''),
          ),
        ),
        const SizedBox(height: 6),
        Prose(block.textInline, style: prose),
      ]),
      StudyGuideBlockKind.aside => column([
        lead(l10n.kindAside, scheme.onSurfaceVariant),
        Prose(block.textInline, style: quiet),
      ]),
      StudyGuideBlockKind.recap => column([
        lead(l10n.kindRecap, scheme.onSurfaceVariant),
        Prose(
          block.textInline,
          style: prose.copyWith(color: scheme.onSurfaceVariant),
        ),
      ]),
    };
  }
}

int _words(String s) =>
    s.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

/// A play button in the guide's start margin, with its time under it:
/// filled for the class playing, hollow for another class (switching to
/// it), and `replay` while it is what the class is on ([isCurrent]).
/// [compact] is a phrase's: smaller, for a row of one or two lines.
class GuidePlayButton extends StatelessWidget {
  const GuidePlayButton({
    super.key,
    required this.play,
    this.isCurrent = false,
    this.compact = false,
  });

  final BlockPlay play;
  final bool isCurrent;
  final bool compact;

  /// "Play from 4:28", or "Play class 059 from 2:14" for another class.
  static String labelOf(AppLocalizations words, BlockPlay play) {
    final time = clockTime(play.start);
    final other = play.otherClass;
    return other == null
        ? words.playFrom(time)
        : words.playClassFrom(other, time);
  }

  @override
  Widget build(BuildContext context) {
    final reader = ReaderColors.of(context);
    final theme = Theme.of(context);
    final time = clockTime(play.start);
    final other = play.otherClass;
    final semantic = labelOf(context.l10n, play);
    final dimension = compact ? 30.0 : 40.0;
    return SelectionContainer.disabled(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tooltip(
            message: semantic,
            excludeFromSemantics: true,
            // Its ink well's tap and focus kept: a screen reader can
            // press it, and Tab reaches it.
            child: Semantics(
              container: true,
              button: true,
              label: semantic,
              child: Material(
                color: other != null ? Colors.transparent : reader.playFill,
                shape: CircleBorder(
                  side: BorderSide(
                    color: other != null
                        ? reader.otherBorder
                        : reader.playBorder,
                    width: other != null ? 1.5 : 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: play.onPressed,
                  child: ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: dimension,
                      child: Icon(
                        isCurrent
                            ? Icons.replay
                            : other != null
                            ? Icons.play_arrow_outlined
                            : Icons.play_arrow_rounded,
                        size: compact ? 18 : 24,
                        color: other != null
                            ? reader.otherIcon
                            : reader.playIcon,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          ExcludeSemantics(
            child: Text(
              time,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: compact ? 10 : null,
                height: compact ? 1.3 : null,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The now-playing rail at the start edge: drawn whole at a quarter of
/// [color]'s strength, and filled from the top by [progress] (0 to 1;
/// repainted, not rebuilt, as it changes).
class RailPainter extends CustomPainter {
  RailPainter({
    required this.progress,
    required this.color,
    required this.textDirection,
  }) : super(repaint: progress);

  final ValueListenable<double?>? progress;
  final Color color;
  final TextDirection textDirection;

  static const width = 3.0;

  /// How much of the rail is filled now (for tests).
  double get filled => (progress?.value ?? 1).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final x = textDirection == TextDirection.ltr ? 0.0 : size.width - width;
    final track = Rect.fromLTWH(x, 0, width, size.height);
    canvas.drawRect(track, Paint()..color = color.withValues(alpha: 0.25));
    canvas.drawRect(
      Rect.fromLTWH(x, 0, width, size.height * filled),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(RailPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.textDirection != textDirection;
}
