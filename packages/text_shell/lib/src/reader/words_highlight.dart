import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../data/line_words.dart';

/// Paints [color] behind the words of its line that are in [words]. [child]
/// is the line's text; its first [leading] characters are not the line's (the
/// play button counts as one). Painted, not styled into the text: the text
/// isn't laid out again as the words change, and a selection in it stays.
class WordsHighlight extends SingleChildRenderObjectWidget {
  const WordsHighlight({
    super.key,
    required this.lineId,
    required this.words,
    required this.leading,
    required this.color,
    required Widget super.child,
  });

  final String lineId;
  final ValueListenable<LineWords?> words;
  final int leading;
  final Color color;

  @override
  RenderWordsHighlight createRenderObject(BuildContext context) =>
      RenderWordsHighlight(lineId, words, leading, color);

  @override
  void updateRenderObject(BuildContext context, RenderWordsHighlight object) =>
      object.update(lineId, words, leading, color);
}

class RenderWordsHighlight extends RenderProxyBox {
  RenderWordsHighlight(this._lineId, this._words, this._leading, this._color);

  String _lineId;
  ValueListenable<LineWords?> _words;
  int _leading;
  Color _color;
  LineWords? _painted;

  void update(
    String lineId,
    ValueListenable<LineWords?> words,
    int leading,
    Color color,
  ) {
    if (words != _words) {
      if (attached) {
        _words.removeListener(_changed);
        words.addListener(_changed);
      }
      _words = words;
    }
    if (lineId == _lineId && leading == _leading && color == _color) return;
    _lineId = lineId;
    _leading = leading;
    _color = color;
    markNeedsPaint();
  }

  LineWords? get _mine => switch (_words.value) {
    final w? when w.lineId == _lineId => w,
    _ => null,
  };

  void _changed() {
    if (_mine != _painted) markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _words.addListener(_changed);
  }

  @override
  void detach() {
    _words.removeListener(_changed);
    super.detach();
  }

  List<Rect> _boxes(LineWords words) {
    RenderParagraph? text;
    void find(RenderObject o) {
      if (text != null) return;
      if (o is RenderParagraph) {
        text = o;
      } else {
        o.visitChildren(find);
      }
    }

    visitChildren(find);
    final paragraph = text;
    if (paragraph == null) return const [];
    final by = paragraph.localToGlobal(Offset.zero, ancestor: this);
    return [
      for (final b in paragraph.getBoxesForSelection(
        TextSelection(
          baseOffset: words.from + _leading,
          extentOffset: words.to + _leading,
        ),
      ))
        b.toRect().shift(by),
    ];
  }

  /// Where [words] of this line are in it, or null when they are nowhere.
  Rect? rectOf(LineWords words) {
    final boxes = _boxes(words);
    return boxes.isEmpty ? null : boxes.reduce((a, b) => a.expandToInclude(b));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final words = _painted = _mine;
    if (words != null) {
      final paint = Paint()..color = _color;
      for (final box in _boxes(words)) {
        context.canvas.drawRRect(
          RRect.fromRectAndRadius(
            box.shift(offset).inflate(1),
            const Radius.circular(3),
          ),
          paint,
        );
      }
    }
    super.paint(context, offset);
  }
}
