/// Paths of the text shell's own pages. The lecture library keeps its own
/// paths (rooted at `/`), so its pages work unchanged in the Classes tab.
abstract final class TextRoutes {
  /// The book: contents and "continue where you left off".
  static const home = '/text';

  /// A chapter; [lineId] scrolls to (and marks) that line. The key is
  /// encoded as one path segment.
  static String chapter(String key, {String? lineId}) => Uri(
    path: '$home/${Uri.encodeComponent(key)}',
    queryParameters: lineId == null ? null : {'line': lineId},
  ).toString();
}
