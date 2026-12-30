import 'package:flutter/foundation.dart';

/// Words of a line, and when a class reads them: finer than the chapter's
/// alignments, which say only when it is on the line. For a book whose lines
/// are paragraphs, which can be taller than the screen.
@immutable
final class LineWords {
  const LineWords({
    required this.lineId,
    required this.from,
    required this.to,
    required this.start,
  });

  final String lineId;

  /// They are `text.substring(from, to)` of the line as the reader shows it
  /// (`ReaderLine.text`; `cleanLineOffset` turns a place in the line's own
  /// text into one there).
  final int from;
  final int to;

  /// When in the class it starts to read them, in seconds.
  final double start;

  @override
  String toString() => 'LineWords($lineId, $from-$to, $start)';
}
