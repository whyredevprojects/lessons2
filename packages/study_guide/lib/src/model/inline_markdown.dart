/// The study files' inline Markdown: `*italic*`, `**bold**`, the two nested
/// (`**… *tzimtzum***`), and a blank line between paragraphs. Nothing else
/// is markup: `[…]` is the writers' editorial brackets, and a `*` that
/// opens or closes nothing stays a literal `*`.
///
/// Emphasis follows CommonMark's delimiter rules (flanking, the rule of
/// three), cut down to `*`: the files are Markdown, and the site renders
/// them with a CommonMark parser, so the two read them alike. Pure Dart;
/// the pane turns the runs into text spans.
library;

/// A stretch of text in one style.
final class InlineRun {
  const InlineRun(this.text, {this.bold = false, this.italic = false});

  final String text;
  final bool bold;
  final bool italic;

  @override
  bool operator ==(Object other) =>
      other is InlineRun &&
      other.text == text &&
      other.bold == bold &&
      other.italic == italic;

  @override
  int get hashCode => Object.hash(text, bold, italic);

  @override
  String toString() =>
      'InlineRun(${[if (bold) 'bold', if (italic) 'italic'].join('+')}'
      '${bold || italic ? ' ' : ''}"$text")';
}

/// One paragraph: its runs, in order.
typedef InlineParagraph = List<InlineRun>;

/// A prose field of a study file, parsed once ([paragraphs]) on first use
/// rather than on every build.
final class InlineText {
  InlineText(this.source);

  /// [source] parsed once and kept: the guides' prose comes from the models
  /// as plain strings, and a widget asks for it on every build.
  factory InlineText.of(String source) {
    if (_cache.length > 4096) _cache.clear();
    return _cache[source] ??= InlineText(source);
  }

  static final _cache = <String, InlineText>{};

  /// The text as written, Markdown and all.
  final String source;

  late final List<InlineParagraph> paragraphs = parseInlineMarkdown(source);

  /// The text without its markup, paragraphs joined by a blank line (for
  /// semantics labels, word counts and tests).
  String get plain =>
      paragraphs.map((p) => p.map((r) => r.text).join()).join('\n\n');

  @override
  String toString() => 'InlineText($source)';
}

/// [source]'s paragraphs (split at blank lines; a single line break inside
/// one reads as a space), each as runs of text with their emphasis. Empty
/// paragraphs are dropped.
List<InlineParagraph> parseInlineMarkdown(String source) => [
  for (final p in source.split(_blankLine))
    if (p.trim().isNotEmpty)
      _parseParagraph(p.trim().replaceAll(_lineBreak, ' ')),
];

final _blankLine = RegExp(r'\n[ \t]*\n');
final _lineBreak = RegExp(r'[ \t]*\n[ \t]*');
final _space = RegExp(r'\s', unicode: true);
final _wordChar = RegExp(r'[\p{L}\p{N}\p{M}]', unicode: true);

bool _isSpace(String? c) => c == null || _space.hasMatch(c);

/// Punctuation for the flanking rules: anything neither a space nor part
/// of a word (letters, digits, combining marks such as Hebrew vowels).
bool _isPunct(String? c) => c != null && !_isSpace(c) && !_wordChar.hasMatch(c);

/// A piece of the paragraph while it is parsed: text with how deep it sits
/// in bold and italic, or a run of `*`s not yet matched ([stars] left).
final class _Node {
  _Node.text(this.text) : stars = 0, canOpen = false, canClose = false;

  _Node.delimiter(this.stars, {required this.canOpen, required this.canClose})
    : text = '',
      length = stars;

  final String text;
  int stars;

  /// The run's length as written (the rule of three counts it).
  int length = 0;
  final bool canOpen;
  final bool canClose;
  int bold = 0;
  int italic = 0;

  bool get isDelimiter => length > 0;
}

InlineParagraph _parseParagraph(String s) {
  final nodes = <_Node>[];
  final chars = s.runes.map(String.fromCharCode).toList();
  final text = StringBuffer();
  var i = 0;
  while (i < chars.length) {
    if (chars[i] != '*') {
      text.write(chars[i]);
      i++;
      continue;
    }
    var j = i;
    while (j < chars.length && chars[j] == '*') {
      j++;
    }
    final before = i > 0 ? chars[i - 1] : null;
    final after = j < chars.length ? chars[j] : null;
    final left =
        !_isSpace(after) &&
        (!_isPunct(after) || _isSpace(before) || _isPunct(before));
    final right =
        !_isSpace(before) &&
        (!_isPunct(before) || _isSpace(after) || _isPunct(after));
    if (text.isNotEmpty) {
      nodes.add(_Node.text(text.toString()));
      text.clear();
    }
    nodes.add(_Node.delimiter(j - i, canOpen: left, canClose: right));
    i = j;
  }
  if (text.isNotEmpty) nodes.add(_Node.text(text.toString()));

  _matchEmphasis(nodes);
  return _runs(nodes);
}

/// CommonMark's "process emphasis" for `*` alone: each closer, left to
/// right, takes the nearest opener before it that may pair with it; two
/// stars a side make bold, one makes italic, and what is left of either run
/// tries again. Delimiters between a matched pair can no longer match.
void _matchEmphasis(List<_Node> nodes) {
  final stack = <int>[]; // indexes of openers still unmatched, in order
  for (var c = 0; c < nodes.length; c++) {
    final closer = nodes[c];
    if (!closer.isDelimiter) continue;
    if (closer.canClose) {
      while (closer.stars > 0) {
        final at = _openerFor(nodes, stack, closer);
        if (at == null) break;
        final opener = nodes[stack[at]];
        final use = closer.stars >= 2 && opener.stars >= 2 ? 2 : 1;
        for (var k = stack[at] + 1; k < c; k++) {
          if (use == 2) {
            nodes[k].bold++;
          } else {
            nodes[k].italic++;
          }
        }
        opener.stars -= use;
        closer.stars -= use;
        // Openers between the pair are now inside it: they stay literal.
        stack.removeRange(at + 1, stack.length);
        if (opener.stars == 0) stack.removeAt(at);
      }
    }
    if (closer.stars > 0 && closer.canOpen) stack.add(c);
  }
}

/// The position in [stack] of the nearest opener [closer] may pair with.
int? _openerFor(List<_Node> nodes, List<int> stack, _Node closer) {
  for (var s = stack.length - 1; s >= 0; s--) {
    final opener = nodes[stack[s]];
    // The rule of three: a run that could both open and close pairs only
    // when the two lengths don't add up to a multiple of three (or both do).
    final either = opener.canClose || closer.canOpen;
    if (either &&
        (opener.length + closer.length) % 3 == 0 &&
        !(opener.length % 3 == 0 && closer.length % 3 == 0)) {
      continue;
    }
    return s;
  }
  return null;
}

/// The nodes as styled runs: unmatched stars as literal text, neighbours of
/// one style merged.
InlineParagraph _runs(List<_Node> nodes) {
  final runs = <InlineRun>[];
  void add(String text, bool bold, bool italic) {
    if (text.isEmpty) return;
    final last = runs.isEmpty ? null : runs.last;
    if (last != null && last.bold == bold && last.italic == italic) {
      runs[runs.length - 1] = InlineRun(
        last.text + text,
        bold: bold,
        italic: italic,
      );
    } else {
      runs.add(InlineRun(text, bold: bold, italic: italic));
    }
  }

  for (final n in nodes) {
    final text = n.isDelimiter ? '*' * n.stars : n.text;
    add(text, n.bold > 0, n.italic > 0);
  }
  return runs;
}
