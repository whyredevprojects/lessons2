import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../text/fonts.dart';
import '../plugin/text_extension.dart';
import 'chapter_classes.dart';

/// "Continue reading": the chapter and place last read. Pure: data in, a
/// tap out.
class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({
    super.key,
    required this.chapterName,
    this.book,
    this.section,
    this.snippet,
    required this.onTap,
  });

  final String chapterName;

  /// The book, when [chapterName] doesn't say.
  final String? book;

  /// The contents entry around the place, when there is one.
  final ContentsEntry? section;

  /// The line's text, when known.
  final String? snippet;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final section = this.section;
    final snippet = this.snippet;
    return Card.filled(
      color: scheme.primaryContainer,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        context.l10n.continueReading,
                        if (book case final book?) directed(book),
                      ].join(' · '),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          chapterName,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (section != null)
                          HebrewText(
                            '${section.marker}  ${section.title}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                            align: startSide(context),
                          ),
                      ],
                    ),
                    if (snippet != null && snippet.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      SizedBox(
                        width: double.infinity,
                        child: HebrewText(
                          snippet,
                          maxLines: 2,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: scheme.onPrimaryContainer,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward, color: scheme.onPrimaryContainer),
            ],
          ),
        ),
      ),
    );
  }
}

/// The class being listened to, or listened to last ([status] says which)
/// and the chapter it is in.
class ListeningCard extends StatelessWidget {
  const ListeningCard({
    super.key,
    required this.lectureTitle,
    required this.chapterName,
    this.book,
    required this.status,
    this.isPlaying = false,
    required this.onTap,
  });

  final String lectureTitle;
  final String chapterName;

  /// The book, when [chapterName] doesn't say.
  final String? book;
  final String status;
  final bool isPlaying;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 10),
          child: Row(
            children: [
              Icon(
                isPlaying ? Icons.graphic_eq : Icons.headphones_outlined,
                color: scheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        status,
                        if (book case final book?) directed(book),
                      ].join(' · '),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    Text(
                      chapterName,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      lectureTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// One chapter in the contents: its [mark] (its number, usually), a one-line
/// Hebrew summary (the layout's, else the opening words), a quiet indicator
/// of the classes aligned to it (or, with [noClasses], quieter colours), and,
/// when the layout gives it contents entries, an expandable outline. Pure:
/// data in, taps out.
class ChapterContentsTile extends StatelessWidget {
  const ChapterContentsTile({
    super.key,
    required this.name,
    required this.mark,
    this.summary,
    this.entries = const [],
    this.classes,
    this.noClasses = false,
    this.expanded = false,
    this.onToggle,
    required this.onOpen,
    required this.onOpenSection,
  });

  final String name;
  final String mark;

  /// Hebrew; null while the chapter loads (or when it is empty).
  final String? summary;

  /// The chapter's contents; the outline (and its toggle) shows only when
  /// any.
  final List<ContentsEntry> entries;

  final ChapterClasses? classes;

  /// There is no class on the chapter, which null [classes] alone doesn't say: they
  /// may still be loading.
  final bool noClasses;
  final bool expanded;
  final VoidCallback? onToggle;
  final VoidCallback onOpen;
  final ValueChanged<ContentsEntry> onOpenSection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final classes = this.classes;
    final summary = this.summary;
    final canExpand = entries.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: noClasses ? '$name, ${context.l10n.noClasses}' : name,
          child: InkWell(
            onTap: onOpen,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
                child: Row(
                  children: [
                    _MarkBadge(mark, quiet: noClasses),
                    const SizedBox(width: 14),
                    Expanded(
                      child: summary == null
                          ? Text(
                              name,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            )
                          : HebrewText(
                              summary,
                              align: startSide(context),
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: noClasses
                                    ? scheme.onSurfaceVariant
                                    : null,
                              ),
                            ),
                    ),
                    if (classes != null) _ClassesIndicator(classes),
                    if (canExpand)
                      IconButton(
                        icon: Icon(
                          expanded ? Icons.expand_less : Icons.expand_more,
                        ),
                        tooltip: expanded
                            ? context.l10n.hideSections
                            : context.l10n.showSections,
                        onPressed: onToggle,
                      )
                    else
                      const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (canExpand && expanded)
          _Outline(entries: entries, onOpenSection: onOpenSection),
      ],
    );
  }
}

/// The side the screen starts on, for Hebrew among the interface's text.
TextAlign startSide(BuildContext context) =>
    switch (Directionality.of(context)) {
      TextDirection.ltr => TextAlign.left,
      TextDirection.rtl => TextAlign.right,
    };

class _MarkBadge extends StatelessWidget {
  const _MarkBadge(this.mark, {required this.quiet});

  final String mark;

  /// A ring rather than a disc.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: quiet ? null : scheme.secondaryContainer,
        border: quiet ? Border.all(color: scheme.outlineVariant) : null,
        shape: BoxShape.circle,
      ),
      child: Text(
        mark,
        style: theme.textTheme.labelLarge?.copyWith(
          color: quiet ? scheme.onSurfaceVariant : scheme.onSecondaryContainer,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _ClassesIndicator extends StatelessWidget {
  const _ClassesIndicator(this.classes);

  final ChapterClasses classes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Tooltip(
      message: classes.description(context.l10n),
      child: Semantics(
        label: classes.description(context.l10n),
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, end: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.headphones_outlined, size: 15, color: color),
              const SizedBox(width: 3),
              // Fixed width, so the icons line up down the list.
              SizedBox(
                width: 16,
                child: Text(
                  '${classes.classes}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Outline extends StatelessWidget {
  const _Outline({required this.entries, required this.onOpenSection});

  final List<ContentsEntry> entries;
  final ValueChanged<ContentsEntry> onOpenSection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final s in entries)
              InkWell(
                onTap: s.lineId == null ? null : () => onOpenSection(s),
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: 16.0 + 18.0 * s.depth,
                    end: 16,
                    top: 8,
                    bottom: 8,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        s.marker,
                        textDirection: TextDirection.ltr,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          s.title,
                          style: hebrewStyle(
                            s.depth == 0
                                ? theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  )
                                : theme.textTheme.bodyMedium,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Hebrew text: right to left, ellipsised to [maxLines].
class HebrewText extends StatelessWidget {
  const HebrewText(
    this.text, {
    this.style,
    this.maxLines = 1,
    this.align = TextAlign.start,
  });

  final String text;
  final TextStyle? style;
  final int maxLines;
  final TextAlign align;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textDirection: TextDirection.rtl,
    textAlign: align,
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
    style: hebrewStyle(style),
  );
}
