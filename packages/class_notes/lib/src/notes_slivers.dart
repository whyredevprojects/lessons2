import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show clockTime;

import 'model.dart';

enum NotesTabContent { summary, chapters, writeup, more }

/// One tab of the notes, as a sliver: the language switch and the notice,
/// then [content] of [edition], laid out in the edition's direction.
class NotesTabSliver extends StatelessWidget {
  const NotesTabSliver({
    super.key,
    required this.edition,
    required this.languages,
    required this.onLanguage,
    required this.onPlay,
    required this.position,
    required this.content,
  });

  final NotesEdition edition;

  /// What the switch offers; with one there is no switch.
  final List<NotesLanguage> languages;
  final ValueChanged<NotesLanguage> onLanguage;
  final ValueChanged<Duration> onPlay;

  /// Where the player is in the class; null while it plays another.
  final ValueListenable<Duration?> position;
  final NotesTabContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notice = edition.notice;
    final summary = edition.summary;
    return Directionality(
      textDirection: edition.language.direction,
      child: SliverMainAxisGroup(
        slivers: [
          if (languages.length > 1)
            SliverToBoxAdapter(
              child: _LanguageSwitch(
                languages: languages,
                selected: edition.language,
                onSelected: onLanguage,
              ),
            ),
          if (notice != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(_inset, 0, _inset, 16),
                child: _Text(
                  notice,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ...switch (content) {
            NotesTabContent.summary => [
              if (summary != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _inset),
                    child: _Text(summary, style: _proseStyle(theme)),
                  ),
                ),
              ..._sections(edition.highlights),
            ],
            NotesTabContent.chapters => [
              _Chapters(
                chapters: edition.chapters,
                position: position,
                onPlay: onPlay,
              ),
            ],
            NotesTabContent.writeup => _sections(edition.writeup, prose: true),
            NotesTabContent.more => _sections(edition.more),
          },
        ],
      ),
    );
  }

  List<Widget> _sections(List<NoteSection> sections, {bool prose = false}) => [
    for (final section in sections)
      if (section.items.isNotEmpty) ...[
        if (section.title case final title?)
          SliverToBoxAdapter(
            child: _SectionTitle(
              title,
              onTap: switch (section.start) {
                final start? => () => onPlay(start),
                null => null,
              },
            ),
          ),
        SliverList.builder(
          itemCount: section.items.length,
          itemBuilder: (context, i) => prose
              ? _Paragraph(section.items[i], onPlay: onPlay)
              : _ItemRow(section.items[i], onPlay: onPlay),
        ),
      ],
  ];
}

/// Between the edge and the content: room for a row's highlight.
const _inset = 8.0;

/// A title over its text.
TextStyle? _titleStyle(TextStyle? base) =>
    base?.copyWith(fontWeight: FontWeight.w600);

TextStyle? _proseStyle(ThemeData theme) =>
    theme.textTheme.bodyLarge?.copyWith(height: 1.5);

/// The edition's starting side, for a text with a direction of its own.
TextAlign _startOf(BuildContext context) =>
    switch (Directionality.of(context)) {
      TextDirection.ltr => TextAlign.left,
      TextDirection.rtl => TextAlign.right,
    };

/// [note] in its own language's direction, against the edition's starting
/// side whatever that language is.
class _Text extends StatelessWidget {
  const _Text(this.note, {this.style});

  final NoteText note;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Text(
      note.text,
      style: style,
      locale: note.language.locale,
      textDirection: note.language.direction,
      textAlign: _startOf(context),
    ),
  );
}

class _LanguageSwitch extends StatelessWidget {
  const _LanguageSwitch({
    required this.languages,
    required this.selected,
    required this.onSelected,
  });

  final List<NotesLanguage> languages;
  final NotesLanguage selected;
  final ValueChanged<NotesLanguage> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(_inset, 0, _inset, 12),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      // The languages keep their places whichever is chosen.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SegmentedButton<NotesLanguage>(
          showSelectedIcon: false,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          segments: [
            for (final l in languages)
              ButtonSegment(
                value: l,
                label: Text(l.name, locale: l.locale),
              ),
          ],
          selected: {selected},
          onSelectionChanged: (s) => onSelected(s.first),
        ),
      ),
    ),
  );
}

/// What a tap plays from: a surface of its own, so its ink scrolls and clips
/// with the list. With no [onTap] it is plain content.
class _Tappable extends StatelessWidget {
  const _Tappable({
    required this.onTap,
    required this.child,
    this.current = false,
  });

  final VoidCallback? onTap;
  final bool current;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: _inset, vertical: 10),
      child: child,
    );
    final onTap = this.onTap;
    if (onTap == null) return body;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: current ? true : null,
        onTapHint: 'play from here',
        child: Material(
          color: current
              ? Theme.of(context).colorScheme.secondaryContainer
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, child: body),
        ),
      ),
    );
  }
}

class _Time extends StatelessWidget {
  const _Time(this.time);

  final Duration time;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      clockTime(time),
      textDirection: TextDirection.ltr,
      textAlign: _startOf(context),
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.primary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// [children] with [start] beside them, on the starting side.
class _Timed extends StatelessWidget {
  const _Timed({required this.start, required this.children});

  final Duration? start;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final start = this.start;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    if (start == null) return body;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 52),
          child: _Time(start),
        ),
        const SizedBox(width: 8),
        Expanded(child: body),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.onTap});

  final NoteText title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: _Tappable(
      onTap: onTap,
      child: Semantics(
        header: true,
        child: _Text(
          title,
          style: _titleStyle(Theme.of(context).textTheme.titleMedium),
        ),
      ),
    ),
  );
}

/// An item of a list.
class _ItemRow extends StatelessWidget {
  const _ItemRow(this.item, {required this.onPlay});

  final NoteItem item;
  final ValueChanged<Duration> onPlay;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final NoteItem(:title, :start) = item;
    return _Tappable(
      onTap: start == null ? null : () => onPlay(start),
      child: _Timed(
        start: start,
        children: [
          if (title != null) ...[
            _Text(title, style: _titleStyle(textTheme.titleSmall)),
            const SizedBox(height: 4),
          ],
          _Text(item.text, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

/// A paragraph of the write-up: the text keeps the full width, its time
/// above it.
class _Paragraph extends StatelessWidget {
  const _Paragraph(this.item, {required this.onPlay});

  final NoteItem item;
  final ValueChanged<Duration> onPlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final NoteItem(:title, :start) = item;
    return _Tappable(
      onTap: start == null ? null : () => onPlay(start),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (start != null) _Time(start),
          if (title != null)
            _Text(title, style: _titleStyle(theme.textTheme.titleSmall)),
          _Text(item.text, style: _proseStyle(theme)),
        ],
      ),
    );
  }
}

/// The chapters, the one under way marked. Rebuilds as the class moves to
/// another chapter, not on every tick.
class _Chapters extends StatefulWidget {
  const _Chapters({
    required this.chapters,
    required this.position,
    required this.onPlay,
  });

  final List<NoteChapter> chapters;
  final ValueListenable<Duration?> position;
  final ValueChanged<Duration> onPlay;

  @override
  State<_Chapters> createState() => _ChaptersState();
}

class _ChaptersState extends State<_Chapters> {
  int? _current;

  int? _find() => chapterAt(widget.chapters, widget.position.value);

  @override
  void initState() {
    super.initState();
    widget.position.addListener(_onPosition);
    _current = _find();
  }

  @override
  void didUpdateWidget(_Chapters old) {
    super.didUpdateWidget(old);
    if (old.position != widget.position) {
      old.position.removeListener(_onPosition);
      widget.position.addListener(_onPosition);
    }
    _current = _find();
  }

  @override
  void dispose() {
    widget.position.removeListener(_onPosition);
    super.dispose();
  }

  void _onPosition() {
    final current = _find();
    if (current != _current) setState(() => _current = current);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    Widget row(NoteChapter c, {required TextStyle? title, bool? current}) =>
        _Tappable(
          current: current ?? false,
          onTap: () => widget.onPlay(c.start),
          child: _Timed(
            start: c.start,
            children: [
              _Text(c.title, style: title),
              if (c.summary case final summary?) ...[
                const SizedBox(height: 4),
                _Text(summary, style: textTheme.bodyMedium),
              ],
            ],
          ),
        );
    return SliverList.builder(
      itemCount: widget.chapters.length,
      itemBuilder: (context, i) {
        final chapter = widget.chapters[i];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row(
              chapter,
              title: _titleStyle(textTheme.titleMedium),
              current: i == _current,
            ),
            for (final sub in chapter.subchapters)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 24),
                child: row(sub, title: _titleStyle(textTheme.titleSmall)),
              ),
          ],
        );
      },
    );
  }
}
