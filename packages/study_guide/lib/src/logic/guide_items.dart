import '../model/study_model.dart';

/// One item of the guide pane's list, in the order it is shown: the guide
/// flattened, so the pane can lay it out lazily and scroll to an item by
/// its index.
sealed class GuideItem {
  const GuideItem();
}

/// The guide's header: title, status and the chapter overview.
final class GuideHeaderItem extends GuideItem {
  const GuideHeaderItem();
}

/// A section's title (tapping it collapses or expands the section).
final class SectionTitleItem extends GuideItem {
  const SectionTitleItem(this.section, {required this.collapsed});

  final int section;
  final bool collapsed;
}

/// A section's "In short" summary.
final class SectionSummaryItem extends GuideItem {
  const SectionSummaryItem(this.section);

  final int section;
}

/// A passage's header: its incipit (from its first line) and "Show in text".
final class PassageHeaderItem extends GuideItem {
  const PassageHeaderItem(this.section, this.passage);

  final int section;
  final int passage;
}

/// A passage's translation, phrase by phrase.
final class PhrasesItem extends GuideItem {
  const PhrasesItem(this.section, this.passage);

  final int section;
  final int passage;
}

/// A block of the class's teaching ([block]: an index into
/// [StudyGuide.blocks]).
final class BlockItem extends GuideItem {
  const BlockItem(this.section, this.passage, this.block);

  final int section;
  final int passage;
  final int block;
}

/// Where the guide moves on to another of its classes: before the first
/// block whose main recording is [lectureId] after a block of another
/// class. [ordinal] is the class's number among the guide's classes (1 for
/// the first), for "Class 2".
final class LectureDividerItem extends GuideItem {
  const LectureDividerItem(this.lectureId, this.ordinal);

  final String lectureId;
  final int ordinal;

  @override
  bool operator ==(Object other) =>
      other is LectureDividerItem &&
      other.lectureId == lectureId &&
      other.ordinal == ordinal;

  @override
  int get hashCode => Object.hash(lectureId, ordinal);
}

/// The guide's footer (the chapter links).
final class GuideFooterItem extends GuideItem {
  const GuideFooterItem();
}

/// A guide flattened into [items], with where each block and line went,
/// and the lines of the text each item stands for.
final class GuideItems {
  GuideItems._(this.items, this._blockItem, this._lineItem, this._itemLines);

  /// [guide]'s items: its header; for each section its title and, unless
  /// [collapsed] (section indexes), its summary and passages (each a
  /// header, its phrases when any is translated and [phrases] is set, then its
  /// blocks, with a lecture divider wherever the class changes); then the
  /// footer.
  ///
  /// [lectures] orders the guide's classes for the dividers' numbers (the
  /// index's list for the chapter); classes it leaves out are numbered
  /// after it, in the order the guide first cites them.
  factory GuideItems(
    StudyGuide guide, {
    List<String> lectures = const [],
    Set<int> collapsed = const {},
    bool phrases = true,
  }) {
    final items = <GuideItem>[const GuideHeaderItem()];
    final blockItem = <int, int>{};
    final lineItem = <String, int>{};
    // Each item's passage's lines, in step with items.
    final itemLines = <List<String>>[const []];
    void add(GuideItem item, List<String> lines) {
      items.add(item);
      itemLines.add(lines);
    }

    final order = [...lectures];
    int ordinal(String lecture) {
      var i = order.indexOf(lecture);
      if (i < 0) {
        order.add(lecture);
        i = order.length - 1;
      }
      return i + 1;
    }

    String? previousLecture;
    var block = 0;
    for (final (s, section) in guide.sections.indexed) {
      final title = items.length;
      final isCollapsed = collapsed.contains(s);
      // A section's title and summary stand for its first passage.
      final opening = section.passages.firstOrNull?.lines ?? const <String>[];
      add(SectionTitleItem(s, collapsed: isCollapsed), opening);
      if (!isCollapsed && section.summary.trim().isNotEmpty) {
        add(SectionSummaryItem(s), opening);
      }
      for (final (p, passage) in section.passages.indexed) {
        if (isCollapsed) {
          for (final line in passage.lines) {
            lineItem.putIfAbsent(line, () => title);
          }
          for (final b in passage.blocks) {
            blockItem[block++] = title;
            previousLecture = b.main?.lecture ?? previousLecture;
          }
          continue;
        }
        final header = items.length;
        final lines = passage.lines;
        add(PassageHeaderItem(s, p), lines);
        for (final line in lines) {
          lineItem.putIfAbsent(line, () => header);
        }
        if (phrases && passage.hasTranslation) add(PhrasesItem(s, p), lines);
        for (final b in passage.blocks) {
          final lecture = b.main?.lecture;
          if (lecture != null) {
            if (previousLecture != null && lecture != previousLecture) {
              // Stands for the block after it.
              add(LectureDividerItem(lecture, ordinal(lecture)), lines);
            } else {
              ordinal(lecture);
            }
            previousLecture = lecture;
          }
          blockItem[block] = items.length;
          add(BlockItem(s, p, block++), lines);
        }
      }
    }
    add(const GuideFooterItem(), const []);
    return GuideItems._(
      List.unmodifiable(items),
      blockItem,
      lineItem,
      List.unmodifiable(itemLines),
    );
  }

  final List<GuideItem> items;
  final Map<int, int> _blockItem;
  final Map<String, int> _lineItem;
  final List<List<String>> _itemLines;

  /// The item showing block [block]: its own, or its section's title when
  /// the section is collapsed; null for no such block.
  int? itemOfBlock(int block) => _blockItem[block];

  /// The item of the passage holding [lineId] (its header, or its
  /// section's title when collapsed); null for a line no passage has.
  int? itemOfLine(String lineId) => _lineItem[lineId];

  /// The lines of the text item [item] stands for: a passage's header,
  /// phrases and blocks their passage's; a section's title (folded or not)
  /// and summary its first passage's; a lecture divider the block after
  /// it's. None for the header, the footer or no such item.
  List<String> linesOf(int item) =>
      item >= 0 && item < _itemLines.length ? _itemLines[item] : const [];

  /// The first of [linesOf] [item], or null for none: the passage it stands
  /// for, by its first line (`itemOfLine(firstLineOf(i)) == i` for a
  /// passage's header, or a folded section's title).
  String? firstLineOf(int item) => linesOf(item).firstOrNull;

  /// The item of the passage holding [lineId] ([itemOfLine]); for a line no
  /// passage has, the passage of the nearest line before it in the text's
  /// [order] that one has, else the guide's first passage. Null for a guide
  /// with no lines.
  int? itemOfTextLine(String lineId, List<String> order) {
    final own = _lineItem[lineId];
    if (own != null) return own;
    for (var i = order.indexOf(lineId) - 1; i >= 0; i--) {
      final item = _lineItem[order[i]];
      if (item != null) return item;
    }
    // The first passage: the first item any line maps to.
    return _lineItem.values.fold<int?>(
      null,
      (first, i) => first == null || i < first ? i : first,
    );
  }
}
