import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell_plugin.dart';

import 'chapter_outline.dart';
import 'section_providers.dart';
import 'section_view.dart';
import 'sections.dart';

/// The book's text by its sections: labelled, nested, numbered sections
/// with their headings and indents, which the reader can hide (the text
/// reads as plain paragraphs then; screen readers keep the labels). The
/// contents list the labelled sections.
///
/// [hasLabels] declares whether the book has any labels, so the headings
/// option is decided up front; left null, it is found by scanning chapters
/// until one has a label ([bookHasLabelsProvider]).
class SectionedTextLayout extends TextLayout {
  const SectionedTextLayout({this.hasLabels});

  final bool? hasLabels;

  @override
  String get id => 'sections';

  @override
  List<Override> get overrides => [
    if (hasLabels case final has?)
      bookHasLabelsProvider.overrideWithValue(AsyncData(has)),
  ];

  @override
  List<TextPref<Object>> get prefs => [showSectionHeadings];

  @override
  List<ReadingOption> get readingOptions => const [_HeadingsOption()];

  @override
  Widget buildText(BuildContext context, ReaderTextScope scope) =>
      _SectionedText(scope: scope);

  @override
  ChapterContents contentsOf(Chapter chapter) => ChapterOutline.of(chapter);
}

/// Whether the reader shows the section headings (numbers, labels and
/// nesting indents). Its key predates the `<id>.<name>` rule: it was a core
/// setting, and users' saved choice stays under it.
final showSectionHeadings = TextPref<bool>('showSectionHeadings', true);

final _flat = Expando<List<ReaderSection>>('flattenChapter');

List<ReaderSection> _sectionsOf(Chapter chapter) =>
    _flat[chapter] ??= flattenChapter(chapter);

class _SectionedText extends ConsumerWidget {
  const _SectionedText({required this.scope});

  final ReaderTextScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Starts the book-wide label check now, so it is usually settled by the
    // time the reading options open and their headings row doesn't appear
    // late.
    ref.listen(bookHasLabelsProvider, (_, _) {});
    final show = ref.watch(showSectionHeadings.provider);
    final sections = _sectionsOf(scope.chapter);
    final styles = show ? sectionHeadingStyles(context, scope.fontSize) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in sections)
          if (styles != null)
            ReaderSectionView(
              section: s,
              indent: scope.fontSize * 0.9,
              textStyle: scope.textStyle,
              numberStyle: styles.number,
              labelStyle: styles.label,
              lineBuilder: scope.line,
            )
          else
            ParagraphText(
              group: TextGroup(semanticLabel: s.label, lines: s.lines),
              scope: scope,
            ),
      ],
    );
  }
}

/// "Section headings": offered when the book has labels (decided
/// book-wide, so it doesn't come and go between chapters; the chapter
/// decides while that loads), and always while they are hidden, so hiding
/// can be undone.
class _HeadingsOption extends ReadingOption {
  const _HeadingsOption();

  @override
  Widget? build(BuildContext context, WidgetRef ref, ReaderScope scope) {
    final show = ref.watch(showSectionHeadings.provider);
    final hasLabels =
        ref.watch(bookHasLabelsProvider).value ??
        (ref
                .watch(readerSectionsProvider(scope.chapterKey))
                .value
                ?.any((s) => s.label != null) ??
            false);
    if (!hasLabels && show) return null;
    return SwitchListTile(
      key: const ValueKey('reading-headings'),
      title: const Text('Section headings'),
      value: show,
      onChanged: (on) => scope.reflow(
        () => ref.read(showSectionHeadings.provider.notifier).set(on),
      ),
      contentPadding: EdgeInsets.zero,
    );
  }
}
