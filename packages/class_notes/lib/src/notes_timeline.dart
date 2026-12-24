/// When each row of a tab starts, in the page's order; which one is under
/// way. By time, not by order: a write-up may tell things out of order.
class NotesTimeline {
  const NotesTimeline(this.rows);

  /// A row without a start is never under way. A [heading] gives way to the
  /// row that starts with it.
  final List<({Duration? start, bool heading})> rows;

  /// The row under way at [position]: the last one started, the first on
  /// the page of those that start together. Null before any, or with no
  /// position.
  int? at(Duration? position) {
    if (position == null) return null;
    int? found;
    for (final (i, row) in rows.indexed) {
      final start = row.start;
      if (start == null || start > position) continue;
      final best = found == null ? null : rows[found];
      if (best == null ||
          start > best.start! ||
          (start == best.start && best.heading && !row.heading)) {
        found = i;
      }
    }
    return found;
  }
}
