import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/duration_utils.dart';

/// The player's progress bar: shows [position] within [duration] and seeks
/// when a tap or a sideways drag ends, with the time under the finger shown
/// until then. Time runs left to right, whatever the language. Disabled while
/// the length is unknown or [onSeek] is null.
///
/// A touch that sets out up or down is somebody scrolling, and never seeks.
/// [Slider] alone doesn't tell: it takes a finger resting on it for a tap
/// before the page starts to scroll, and where nothing else competes for the
/// gesture (the mini player) it takes a drag in any direction.
class SeekSlider extends StatefulWidget {
  const SeekSlider({
    super.key,
    required this.position,
    required this.duration,
    this.onSeek,
    this.theme,
  });

  final Duration position;
  final Duration? duration;

  /// Called once for each seek, when the finger or the mouse lets go.
  final ValueChanged<Duration>? onSeek;

  /// The slider theme, typically `SliderTheme.of(context).copyWith(…)`;
  /// the ambient one when null.
  final SliderThemeData? theme;

  @override
  State<SeekSlider> createState() => _SeekSliderState();
}

class _SeekSliderState extends State<SeekSlider> {
  /// Where the bar is held, from 0 to 1; null when it isn't.
  double? _held;

  /// The finger on the bar and where it came down, until its direction is
  /// known.
  int? _pointer;
  Offset _down = Offset.zero;

  /// The touch on the bar turned out to be a scroll.
  bool _scrolling = false;

  void _onPointerDown(PointerDownEvent event) {
    _scrolling = false;
    final precise =
        event.kind == PointerDeviceKind.mouse ||
        event.kind == PointerDeviceKind.trackpad;
    _pointer = precise ? null : event.pointer;
    _down = event.position;
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    final moved = event.position - _down;
    // Less than the distance at which a scroll or a drag wins the gesture, so
    // that this is settled first.
    if (moved.distance < kTouchSlop / 2) return;
    _pointer = null;
    if (moved.dy.abs() > moved.dx.abs()) _letGo();
  }

  void _onPointerCancel(PointerCancelEvent event) => _letGo();

  void _letGo() {
    _scrolling = true;
    if (_held != null) setState(() => _held = null);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.duration?.inMilliseconds ?? 0;
    final progress = total > 0 ? widget.position.inMilliseconds / total : 0.0;
    final seek = widget.onSeek;
    final enabled = seek != null && total > 0;
    Duration at(double value) =>
        Duration(milliseconds: (value * total).round());
    final held = enabled ? _held : null;
    final slider = Slider(
      value: (held ?? progress).clamp(0.0, 1.0),
      label: held == null ? null : formatPosition(at(held)),
      onChanged: enabled
          ? (value) {
              if (!_scrolling) setState(() => _held = value);
            }
          : null,
      onChangeEnd: enabled
          ? (value) {
              if (_scrolling) return;
              setState(() => _held = null);
              seek(at(value));
            }
          : null,
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Listener(
        onPointerDown: _onPointerDown,
        onPointerMove: _onPointerMove,
        onPointerCancel: _onPointerCancel,
        child: SliderTheme(
          data: (widget.theme ?? SliderTheme.of(context)).copyWith(
            showValueIndicator: ShowValueIndicator.onDrag,
          ),
          child: slider,
        ),
      ),
    );
  }
}
